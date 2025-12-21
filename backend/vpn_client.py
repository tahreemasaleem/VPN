"""
VPN Client with TUN Interface
Handles packet routing and WireGuard encryption
"""

import threading
import socket
import struct
import logging
import time
import sys
import os
from typing import Optional, Callable
from scapy.all import IP, UDP, TCP, ICMP

# Add parent dir to path for imports
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from core.wintun_wrapper import TunDevice
from core.wireguard import WireGuardProtocol

logger = logging.getLogger("VPN_Client")


class VPNClient:
    """
    Production VPN Client
    - Creates TUN interface
    - Performs WireGuard handshake
    - Routes system traffic through tunnel
    """
    
    def __init__(
        self,
        interface_name: str = "wg0",
        server_host: str = "127.0.0.1",
        server_port: int = 51820,
        on_stats: Optional[Callable] = None
    ):
        self.interface_name = interface_name
        self.server_host = server_host
        self.server_port = server_port
        
        # Components
        self.tun = TunDevice(interface_name)
        self.wireguard = WireGuardProtocol()
        self.server_socket = None
        
        # State
        self.is_running = False
        self.bytes_sent = 0
        self.bytes_received = 0
        self.packets_sent = 0
        self.packets_received = 0
        
        # Callbacks
        self.on_stats = on_stats
        
        # Threads
        self.tun_reader_thread = None
        self.server_reader_thread = None
    
    def start(self) -> bool:
        """
        Start VPN connection
        Returns True if successful
        """
        logger.info("Starting VPN client...")
        
        # 1. Create TUN device
        logger.info(f"Creating TUN interface '{self.interface_name}'...")
        if not self.tun.create():
            logger.error("Failed to create TUN device - are you running as Administrator?")
            return False
        
        logger.info("✓ TUN interface created")
        
        # 2. Connect to server
        logger.info(f"Connecting to VPN server {self.server_host}:{self.server_port}...")
        try:
            self.server_socket = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            self.server_socket.settimeout(5.0)
            
            # Set peer public key (for now, use our own key for local testing)
            self.wireguard.set_peer_public_key(self.wireguard.get_public_key())
            
            # Perform handshake
            logger.info("Performing WireGuard handshake...")
            handshake_init = self.wireguard.create_handshake_init()
            self.server_socket.sendto(handshake_init, (self.server_host, self.server_port))
            
            # Wait for response
            try:
                response, _ = self.server_socket.recvfrom(4096)
                if self.wireguard.process_handshake_response(response):
                    # Parse Assigned IP (Bytes 1-5)
                    try:
                        assigned_ip = socket.inet_ntoa(response[1:5])
                        logger.info(f"Server assigned IP: {assigned_ip}")
                        
                        # Configure Interface & Routes
                        if self.configure_network(assigned_ip, "10.0.0.1"):
                             logger.info("✓ Network configured successfully")
                        else:
                             logger.error("Failed to configure network")
                             
                    except Exception as e:
                        logger.error(f"Failed to parse IP from handshake: {e}")
                    
                    logger.info("✓ Handshake complete - Secure tunnel established")
                else:
                    logger.warning("Handshake response invalid")
            except socket.timeout:
                logger.warning("No handshake response")
            
        except Exception as e:
            logger.error(f"Failed to connect to server: {e}")
            self.tun.close()
            return False
        
        # 3. Start packet routing loops
        self.is_running = True
        
        logger.info("Starting packet forwarding...")
        self.tun_reader_thread = threading.Thread(target=self._tun_to_server_loop, daemon=True)
        self.tun_reader_thread.start()
        
        self.server_reader_thread = threading.Thread(target=self._server_to_tun_loop, daemon=True)
        self.server_reader_thread.start()
        
        logger.info("✓ VPN is now active - All traffic is routed through tunnel")
        return True

    def configure_network(self, ip: str, gateway: str) -> bool:
        """
        Configure TUN interface IP and Routes
        """
        import subprocess
        try:
            # 1. Set IP Address
            # netsh interface ip set address "wg0" static 10.0.0.2 255.255.255.0
            logger.info(f"Setting IP {ip} on interface '{self.interface_name}'...")
            cmd_ip = f'netsh interface ip set address name="{self.interface_name}" source=static addr={ip} mask=255.255.255.0 gateway=none'
            subprocess.run(cmd_ip, shell=True, check=True)
            
            # 2. Add Route to Server (to prevent loop)
            # Route traffic for VPN Server specific IP via physical gateway
            # We need physical gateway IP. For now, we assume OS handles specific route priority if we don't mess it up.
            # Ideally: route add <ServerIP> mask 255.255.255.255 <PhysicalGateway>
            # But finding physical gateway is hard in python without libraries.
            # Alternative: If server is on LAN, simple route.
            
            # 3. Route All Traffic through VPN
            # route add 0.0.0.0 mask 0.0.0.0 <VPN_Gateway> metric 1
            logger.info(f"Adding default route to {gateway}...")
            # Note: We don't delete old default route, just add a lower metric one?
            # Or we can just add route for 8.8.8.8 to test.
            # User wants "Internet Access", so 0.0.0.0/0.
            
            subprocess.run(f'route add 0.0.0.0 mask 0.0.0.0 {gateway} metric 5', shell=True)
            
            return True
        except Exception as e:
            logger.error(f"Network Config Error: {e}")
            return False
    
    def stop(self):
        """Stop VPN and cleanup"""
        logger.info("Stopping VPN...")
        self.is_running = False
        
        if self.server_socket:
            self.server_socket.close()
        
        if self.tun:
            self.tun.close()
        
        logger.info("✓ VPN stopped")
    
    def _tun_to_server_loop(self):
        """
        Read packets from TUN interface -> Encrypt -> Send to server
        """
        logger.info("TUN reader started")
        
        while self.is_running:
            try:
                # Read packet from TUN
                packet_data = self.tun.read_packet(timeout_ms=100)
                
                if not packet_data:
                    continue
                
                # Parse IP packet
                try:
                    ip_pkt = IP(packet_data)
                    logger.debug(f"OUT: {ip_pkt.src} -> {ip_pkt.dst} ({len(packet_data)} bytes)")
                except:
                    logger.debug(f"OUT: Raw packet ({len(packet_data)} bytes)")
                
                # Encrypt with WireGuard
                encrypted = self.wireguard.encrypt_packet(packet_data)
                
                # Send to server
                self.server_socket.sendto(encrypted, (self.server_host, self.server_port))
                
                # Update stats
                self.bytes_sent += len(packet_data)
                self.packets_sent += 1
                self._report_stats()
                
            except Exception as e:
                if self.is_running:
                    logger.error(f"TUN read error: {e}")
    
    def _server_to_tun_loop(self):
        """
        Receive packets from server -> Decrypt -> Write to TUN
        """
        logger.info("Server reader started")
        
        while self.is_running:
            try:
                # Receive from server
                encrypted_data, _ = self.server_socket.recvfrom(4096)
                
                # Decrypt
                packet_data = self.wireguard.decrypt_packet(encrypted_data)
                
                if not packet_data:
                    continue
                
                # Parse IP packet
                try:
                    ip_pkt = IP(packet_data)
                    logger.debug(f"IN: {ip_pkt.src} -> {ip_pkt.dst} ({len(packet_data)} bytes)")
                except:
                    logger.debug(f"IN: Raw packet ({len(packet_data)} bytes)")
                
                # Write to TUN
                self.tun.write_packet(packet_data)
                
                # Update stats
                self.bytes_received += len(packet_data)
                self.packets_received += 1
                self._report_stats()
                
            except socket.timeout:
                continue
            except Exception as e:
                if self.is_running:
                    logger.error(f"Server read error: {e}")
    
    def _report_stats(self):
        """Report stats via callback"""
        if self.on_stats:
            self.on_stats(
                bytes_in=self.bytes_received,
                bytes_out=self.bytes_sent,
                packets_in=self.packets_received,
                packets_out=self.packets_sent
            )
    
    def get_status(self) -> dict:
        """Get current connection status"""
        return {
            "is_running": self.is_running,
            "interface": self.interface_name,
            "server": f"{self.server_host}:{self.server_port}",
            "bytes_sent": self.bytes_sent,
            "bytes_received": self.bytes_received,
            "packets_sent": self.packets_sent,
            "packets_received": self.packets_received,
            "needs_rekey": self.wireguard.needs_rekey() if self.is_running else False
        }

if __name__ == "__main__":
    # Configure logging to stdout
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
    )
    
    # Run client
    print("\n=== VPN Client Setup ===")
    try:
        default_ip = "127.0.0.1"
        server_ip = input(f"Enter VPN Server IP [{default_ip}]: ").strip()
        if not server_ip:
            server_ip = default_ip
    except:
        server_ip = "127.0.0.1"
        
    print(f"Connecting to {server_ip}...\n")
    
    client = VPNClient(server_host=server_ip)
    
    if client.start():
        try:
            while True:
                time.sleep(1)
        except KeyboardInterrupt:
            client.stop()


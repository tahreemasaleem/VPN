# VPN

**Laptop A (Server)**: The computer that has the internet connection you want to share.

**Laptop B (Client)**: The computer that needs to connect to the VPN.

## Part 1: Prepare Laptop A (Server)

**Open Command Prompt (Cmd)**:
- Press Windows Key + R, type cmd, and press Enter.
- Type ipconfig and press Enter.
- Look for "IPv4 Address" under your calling Wi-Fi or Ethernet adapter.
- WRITE THIS DOWN. (Example: 192.168.1.15) -> This is your SERVER IP.

**Start the VPN Server**:
- Go to your Desktop/vpn folder.
- Right-click DEBUG_NAT.bat and select Run as Administrator. (Wait for it to finish).
- Double-click RUN_SERVER_ADMIN.bat.
- Click Yes to the Admin prompt.
- A black window should appear and stay open. It says: "VPN Server started..."

## Part 2: Prepare Laptop B (Client)

**Copy the VPN Folder**:
- Copy the entire vpn folder from Laptop A to Laptop B (use a USB drive or network share).
- Note: Laptop B must have Python installed.(Run SETUP_CLIENT_ENV on client's laptop if there is no python environment)

**Start the VPN Client**:
- Go to the vpn folder on Laptop B.
- Double-click RUN_CLIENT_ADMIN.bat.
- Click Yes to the Admin prompt.

**Enter Server IP**:
- The black window will ask: Enter VPN Server IP [127.0.0.1]:
- Type the SERVER IP you wrote down in Part 1 (e.g., 192.168.1.15).
- Press Enter.

**Success Check**:
- You should see: "Network configured successfully" and "VPN is now active".
- Don't close the window.

## Part 3: Verify Internet

- On Laptop B (Client), open a new Command Prompt.
- Type ping 8.8.8.8 and press Enter.
- If you get replies (e.g., Reply from 8.8.8.8...), IT WORKS!
- Type ipconfig.
- You should see an adapter with IP 10.0.0.2.

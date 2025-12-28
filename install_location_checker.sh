#!/bin/bash

# ============================================
# 🚀 VPN LOCATION CHECKER - AUTO INSTALLER
# ============================================

echo ""
echo "========================================"
echo "   VPN LOCATION CHECKER v5.0"
echo "   Auto Installer for Kali Linux"
echo "========================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Print functions
print_info() {
    echo -e "${BLUE}[*]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Detect if Kali Linux
detect_kali() {
    if grep -q "Kali" /etc/os-release 2>/dev/null || [ -f /etc/debian_version ] && uname -a | grep -qi "kali"; then
        return 0
    else
        return 1
    fi
}

# Check Python with virtual environment
setup_python_env() {
    print_info "Setting up Python environment..."
    
    # Check Python3
    if ! command -v python3 &>/dev/null; then
        print_error "Python3 not found!"
        print_info "Installing Python3..."
        sudo apt update && sudo apt install python3 python3-venv python3-pip -y
    fi
    
    # Create virtual environment
    if [ ! -d "venv" ]; then
        print_info "Creating virtual environment..."
        python3 -m venv venv
        
        if [ $? -eq 0 ]; then
            print_success "Virtual environment created"
        else
            print_error "Failed to create venv"
            print_info "Installing python3-venv..."
            sudo apt install python3-venv -y
            python3 -m venv venv
        fi
    fi
    
    # Activate virtual environment
    print_info "Activating virtual environment..."
    source venv/bin/activate
    
    # Upgrade pip
    print_info "Upgrading pip..."
    pip install --upgrade pip
}

# Install required packages
install_packages() {
    print_info "Installing required packages..."
    
    # System packages
    print_info "Installing system packages..."
    sudo apt update
    sudo apt install -y curl wget jq net-tools whois dnsutils
    
    # Python packages in virtual env
    print_info "Installing Python packages..."
    
    # Check if we're in virtual environment
    if [ -z "$VIRTUAL_ENV" ]; then
        source venv/bin/activate
    fi
    
    pip install requests beautifulsoup4 lxml
}

# Create main Python script
create_main_script() {
    print_info "Creating main script..."
    
    cat > "vpn_location_checker.py" << 'EOF'
#!/usr/bin/env python3
"""
🌍 VPN LOCATION DETECTOR v5.0
Ultimate IP location checker with VPN detection
"""

import requests
import json
import sys
import os
import socket
import subprocess
import platform
from datetime import datetime
from urllib.parse import urlparse
import time

# =============== CONFIGURATION ===============
FREE_APIS = [
    "https://ipapi.co/{ip}/json/",
    "http://ip-api.com/json/{ip}",
    "https://ipwho.is/{ip}",
    "https://geolocation-db.com/json/{ip}",
    "https://api.ip.sb/geoip/{ip}",
    "https://freeipapi.com/api/json/{ip}",
    "https://api.ipdata.co/{ip}?api-key=test"
]

VPN_DETECTION_APIS = [
    "https://ipinfo.io/{ip}/json",
    "https://vpnapi.io/api/{ip}?key=free"
]

REVERSE_GEOCODE_API = "https://nominatim.openstreetmap.org/reverse?format=json&lat={lat}&lon={lon}"

# =============== COLORS ===============
class Colors:
    RED = '\033[91m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    PURPLE = '\033[95m'
    CYAN = '\033[96m'
    WHITE = '\033[97m'
    BOLD = '\033[1m'
    UNDERLINE = '\033[4m'
    END = '\033[0m'

# =============== UTILITY FUNCTIONS ===============
def clear_screen():
    os.system('clear')

def print_banner():
    clear_screen()
    print(f"{Colors.BOLD}{Colors.CYAN}")
    print("╔══════════════════════════════════════════════════════════╗")
    print("║               🌍 VPN LOCATION DETECTOR v5.0             ║")
    print("║           Ultimate IP Geolocation with VPN Check         ║")
    print("╚══════════════════════════════════════════════════════════╝")
    print(f"{Colors.END}")
    print(f"{Colors.YELLOW}Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"System: {platform.system()} {platform.release()}")
    print(f"{'='*65}{Colors.END}\n")

def validate_ip(ip):
    try:
        socket.inet_aton(ip)
        return True
    except:
        try:
            socket.inet_pton(socket.AF_INET6, ip)
            return True
        except:
            return False

def get_public_ip():
    services = [
        'https://api.ipify.org',
        'https://icanhazip.com',
        'https://checkip.amazonaws.com',
        'https://ifconfig.me/ip'
    ]
    
    for service in services:
        try:
            response = requests.get(service, timeout=3)
            if response.status_code == 200:
                return response.text.strip()
        except:
            continue
    return None

# =============== LOCATION FUNCTIONS ===============
def get_location_data(ip):
    print(f"{Colors.BLUE}[1/4] 🔍 Getting location for {ip}...{Colors.END}")
    
    results = []
    
    for api_url in FREE_APIS:
        try:
            url = api_url.format(ip=ip)
            domain = urlparse(url).netloc
            
            print(f"   📡 {domain:20}", end=' ')
            
            response = requests.get(url, timeout=5, headers={
                'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36'
            })
            
            if response.status_code == 200:
                data = response.json()
                
                # Parse based on API
                location = {}
                
                if 'ip-api.com' in url and data.get('status') == 'success':
                    location = {
                        'ip': ip,
                        'country': data.get('country'),
                        'country_code': data.get('countryCode'),
                        'region': data.get('regionName'),
                        'city': data.get('city'),
                        'zip': data.get('zip'),
                        'lat': data.get('lat'),
                        'lon': data.get('lon'),
                        'isp': data.get('isp'),
                        'org': data.get('org'),
                        'as': data.get('as'),
                        'timezone': data.get('timezone'),
                        'source': 'ip-api.com'
                    }
                
                elif 'ipapi.co' in url:
                    location = {
                        'ip': ip,
                        'country': data.get('country_name'),
                        'country_code': data.get('country_code'),
                        'region': data.get('region'),
                        'city': data.get('city'),
                        'zip': data.get('postal'),
                        'lat': data.get('latitude'),
                        'lon': data.get('longitude'),
                        'isp': data.get('org'),
                        'timezone': data.get('timezone'),
                        'source': 'ipapi.co'
                    }
                
                elif 'ipwho.is' in url and data.get('success'):
                    location = {
                        'ip': ip,
                        'country': data.get('country'),
                        'country_code': data.get('country_code'),
                        'region': data.get('region'),
                        'city': data.get('city'),
                        'zip': data.get('postal'),
                        'lat': data.get('latitude'),
                        'lon': data.get('longitude'),
                        'isp': data.get('isp'),
                        'timezone': data.get('timezone'),
                        'source': 'ipwho.is'
                    }
                
                if location:
                    results.append(location)
                    print(f"{Colors.GREEN}✓{Colors.END}")
                else:
                    print(f"{Colors.YELLOW}~{Colors.END}")
                    
            else:
                print(f"{Colors.RED}✗{Colors.END}")
                
        except Exception as e:
            print(f"{Colors.RED}✗{Colors.END}")
            continue
    
    return results

# =============== VPN DETECTION ===============
def detect_vpn_proxy(ip):
    print(f"{Colors.BLUE}[2/4] 🔒 Checking VPN/Proxy...{Colors.END}")
    
    vpn_keywords = [
        'vpn', 'proxy', 'hosting', 'datacenter', 'server', 'cloud',
        'amazon', 'google', 'microsoft', 'digitalocean', 'linode',
        'vultr', 'ovh', 'hetzner', 'rackspace', 'leaseweb'
    ]
    
    try:
        url = f"https://ipinfo.io/{ip}/json"
        response = requests.get(url, timeout=5)
        data = response.json()
        
        org = data.get('org', '').lower()
        hostname = data.get('hostname', '').lower()
        
        for keyword in vpn_keywords:
            if keyword in org or keyword in hostname:
                return True, data.get('org', 'VPN/Proxy Service')
        
        # Check if it's a datacenter IP
        if any(x in org for x in ['as', 'llc', 'inc', 'ltd', 'corp']):
            return True, org
        
        return False, data.get('org', 'Unknown')
        
    except:
        return False, "Unknown"

# =============== REVERSE GEOCODING ===============
def get_detailed_address(lat, lon):
    print(f"{Colors.BLUE}[3/4] 🏘️ Getting detailed address...{Colors.END}")
    
    try:
        url = REVERSE_GEOCODE_API.format(lat=lat, lon=lon)
        headers = {
            'User-Agent': 'VPN-Location-Checker/5.0 (contact@example.com)'
        }
        
        response = requests.get(url, headers=headers, timeout=8)
        data = response.json()
        
        if 'address' in data:
            addr = data['address']
            
            detailed = {
                'road': addr.get('road'),
                'village': addr.get('village') or addr.get('hamlet'),
                'suburb': addr.get('suburb'),
                'city': addr.get('city') or addr.get('town'),
                'county': addr.get('county'),
                'state_district': addr.get('state_district'),
                'state': addr.get('state'),
                'postcode': addr.get('postcode'),
                'country': addr.get('country'),
                'full_address': data.get('display_name', '')
            }
            
            # Filter empty values
            detailed = {k: v for k, v in detailed.items() if v}
            return detailed
            
    except Exception as e:
        print(f"   {Colors.RED}Error: {str(e)[:50]}...{Colors.END}")
    
    return None

# =============== NETWORK INFO ===============
def get_network_info():
    print(f"{Colors.BLUE}[4/4] 📡 Getting network information...{Colors.END}")
    
    info = {}
    
    try:
        # Get current interfaces
        if platform.system() == 'Linux':
            result = subprocess.run(['ip', 'addr', 'show'], capture_output=True, text=True)
            interfaces = []
            for line in result.stdout.split('\n'):
                if 'inet ' in line and '127.0.0.1' not in line:
                    interfaces.append(line.strip())
            info['interfaces'] = interfaces
        
        # Get DNS
        try:
            with open('/etc/resolv.conf', 'r') as f:
                dns_servers = [line.strip() for line in f if 'nameserver' in line]
                info['dns'] = dns_servers
        except:
            info['dns'] = []
        
        # Get gateway
        try:
            result = subprocess.run(['ip', 'route', 'show', 'default'], capture_output=True, text=True)
            info['gateway'] = result.stdout.strip()
        except:
            info['gateway'] = 'Unknown'
            
    except Exception as e:
        info['error'] = str(e)
    
    return info

# =============== DISPLAY RESULTS ===============
def display_results(ip, locations, vpn_info, detailed_addr, network_info):
    print(f"\n{Colors.BOLD}{Colors.PURPLE}{'='*70}{Colors.END}")
    print(f"{Colors.BOLD}{Colors.PURPLE}📊 COMPLETE LOCATION REPORT{Colors.END}")
    print(f"{Colors.PURPLE}{'='*70}{Colors.END}")
    
    if not locations:
        print(f"{Colors.RED}❌ No location data found!{Colors.END}")
        return
    
    # Use first location data
    loc = locations[0]
    
    print(f"\n{Colors.BOLD}🌐 IP INFORMATION:{Colors.END}")
    print(f"   IP Address: {Colors.CYAN}{ip}{Colors.END}")
    
    # VPN detection
    is_vpn, vpn_org = vpn_info
    if is_vpn:
        print(f"   VPN/Proxy: {Colors.RED}✅ YES ({vpn_org}){Colors.END}")
    else:
        print(f"   VPN/Proxy: {Colors.GREEN}❌ NO{Colors.END}")
    
    print(f"\n{Colors.BOLD}📍 GEO-LOCATION:{Colors.END}")
    print(f"   Country: {Colors.YELLOW}{loc.get('country', 'N/A')}{Colors.END}")
    print(f"   Region: {loc.get('region', 'N/A')}")
    print(f"   City: {loc.get('city', 'N/A')}")
    print(f"   ZIP: {loc.get('zip', 'N/A')}")
    print(f"   ISP: {loc.get('isp', 'N/A')}")
    print(f"   Organization: {loc.get('org', 'N/A')}")
    print(f"   Timezone: {loc.get('timezone', 'N/A')}")
    
    if loc.get('lat') and loc.get('lon'):
        print(f"   Coordinates: {loc['lat']}, {loc['lon']}")
    
    # Detailed address
    if detailed_addr:
        print(f"\n{Colors.BOLD}🏠 DETAILED ADDRESS:{Colors.END}")
        
        address_map = {
            'road': 'Street',
            'village': 'Village',
            'suburb': 'Suburb',
            'city': 'City',
            'county': 'County',
            'state_district': 'District',
            'state': 'State',
            'country': 'Country',
            'postcode': 'Postal Code'
        }
        
        for key, label in address_map.items():
            if key in detailed_addr:
                print(f"   {label}: {Colors.GREEN}{detailed_addr[key]}{Colors.END}")
        
        if 'full_address' in detailed_addr:
            print(f"\n   📝 Full Address: {detailed_addr['full_address']}")
    
    # Maps links
    if loc.get('lat') and loc.get('lon'):
        lat, lon = loc['lat'], loc['lon']
        
        print(f"\n{Colors.BOLD}🗺️ MAP LINKS:{Colors.END}")
        print(f"   Google Maps: {Colors.CYAN}https://maps.google.com/?q={lat},{lon}{Colors.END}")
        print(f"   OpenStreetMap: {Colors.CYAN}https://www.openstreetmap.org/#map=15/{lat}/{lon}{Colors.END}")
    
    # Network info
    if network_info:
        print(f"\n{Colors.BOLD}📶 NETWORK INFORMATION:{Colors.END}")
        
        if 'interfaces' in network_info and network_info['interfaces']:
            print(f"   Network Interfaces:")
            for iface in network_info['interfaces'][:3]:  # Show first 3
                print(f"     {Colors.YELLOW}{iface}{Colors.END}")
        
        if 'dns' in network_info and network_info['dns']:
            print(f"   DNS Servers:")
            for dns in network_info['dns'][:2]:
                print(f"     {dns}")
    
    # Other API results
    if len(locations) > 1:
        print(f"\n{Colors.BOLD}📊 OTHER API RESULTS:{Colors.END}")
        for i, other_loc in enumerate(locations[1:4], 1):  # Show first 3 others
            city = other_loc.get('city', 'Unknown')
            source = other_loc.get('source', 'Unknown')
            print(f"   {source}: {city}")
    
    print(f"\n{Colors.PURPLE}{'='*70}{Colors.END}")
    
    # Save option
    try:
        save = input(f"\n{Colors.YELLOW}Save report to file? (y/n): {Colors.END}").strip().lower()
        if save == 'y':
            save_report(ip, loc, vpn_info, detailed_addr)
    except:
        pass

def save_report(ip, location, vpn_info, detailed_addr):
    filename = f"location_report_{ip}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt"
    
    with open(filename, 'w') as f:
        f.write("="*60 + "\n")
        f.write("VPN LOCATION CHECKER REPORT\n")
        f.write("="*60 + "\n\n")
        
        f.write(f"IP Address: {ip}\n")
        f.write(f"Checked at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
        
        f.write("LOCATION DATA:\n")
        f.write("-"*40 + "\n")
        f.write(f"Country: {location.get('country', 'N/A')}\n")
        f.write(f"City: {location.get('city', 'N/A')}\n")
        f.write(f"ISP: {location.get('isp', 'N/A')}\n")
        f.write(f"Coordinates: {location.get('lat', 'N/A')}, {location.get('lon', 'N/A')}\n\n")
        
        f.write("VPN DETECTION:\n")
        f.write("-"*40 + "\n")
        is_vpn, org = vpn_info
        f.write(f"VPN/Proxy: {'YES' if is_vpn else 'NO'}\n")
        f.write(f"Organization: {org}\n\n")
        
        if detailed_addr:
            f.write("DETAILED ADDRESS:\n")
            f.write("-"*40 + "\n")
            for key, value in detailed_addr.items():
                if key != 'full_address':
                    f.write(f"{key}: {value}\n")
    
    print(f"\n{Colors.GREEN}✅ Report saved: {filename}{Colors.END}")

# =============== MAIN MENU ===============
def check_single_ip(ip=None):
    if not ip:
        ip = input(f"{Colors.YELLOW}Enter IP address: {Colors.END}").strip()
    
    if not validate_ip(ip):
        print(f"{Colors.RED}❌ Invalid IP address!{Colors.END}")
        return
    
    print(f"\n{Colors.BOLD}{'='*65}{Colors.END}")
    print(f"{Colors.BOLD}🔍 Checking: {ip}{Colors.END}")
    print(f"{Colors.BOLD}{'='*65}{Colors.END}")
    
    # Get data
    locations = get_location_data(ip)
    
    if not locations:
        print(f"{Colors.RED}❌ No location data available{Colors.END}")
        return
    
    vpn_info = detect_vpn_proxy(ip)
    
    detailed_addr = None
    if locations[0].get('lat') and locations[0].get('lon'):
        detailed_addr = get_detailed_address(locations[0]['lat'], locations[0]['lon'])
    
    network_info = get_network_info()
    
    # Display results
    display_results(ip, locations, vpn_info, detailed_addr, network_info)

def bulk_check():
    print(f"\n{Colors.BLUE}BULK IP CHECK{Colors.END}")
    print(f"{Colors.YELLOW}Enter IPs separated by comma or space:{Colors.END}")
    
    ips_input = input("IPs: ").strip()
    
    # Split by comma or space
    import re
    ip_list = re.split(r'[,\s]+', ips_input)
    
    valid_ips = []
    for ip in ip_list:
        if ip and validate_ip(ip):
            valid_ips.append(ip)
        elif ip:
            print(f"{Colors.RED}  ❌ {ip} - Invalid IP{Colors.END}")
    
    if valid_ips:
        for ip in valid_ips:
            check_single_ip(ip)
            print("\n")
    else:
        print(f"{Colors.RED}No valid IPs found!{Colors.END}")

def main_menu():
    print_banner()
    
    # Show current IP
    current_ip = get_public_ip()
    if current_ip:
        print(f"{Colors.GREEN}📱 Your current public IP: {current_ip}{Colors.END}")
    
    while True:
        print(f"\n{Colors.BOLD}MAIN MENU:{Colors.END}")
        print(f"  1. Check single IP")
        print(f"  2. Check current IP ({current_ip or 'N/A'})")
        print(f"  3. Bulk check multiple IPs")
        print(f"  4. Test VPN IPs (Common VPN servers)")
        print(f"  5. Exit\n")
        
        try:
            choice = input(f"{Colors.YELLOW}Select option (1-5): {Colors.END}").strip()
            
            if choice == '1':
                check_single_ip()
            
            elif choice == '2':
                if current_ip:
                    check_single_ip(current_ip)
                else:
                    print(f"{Colors.RED}Could not get current IP{Colors.END}")
            
            elif choice == '3':
                bulk_check()
            
            elif choice == '4':
                test_vpn_ips()
            
            elif choice == '5':
                print(f"\n{Colors.GREEN}Goodbye! 👋{Colors.END}")
                break
            
            else:
                print(f"{Colors.RED}Invalid choice!{Colors.END}")
        
        except KeyboardInterrupt:
            print(f"\n{Colors.YELLOW}Exiting...{Colors.END}")
            break

def test_vpn_ips():
    """Test with common VPN server IPs"""
    common_vpn_ips = [
        "8.8.8.8",           # Google DNS
        "1.1.1.1",           # Cloudflare
        "208.67.222.222",    # OpenDNS
        "185.220.101.62",    # Tor node
        "5.2.77.146",        # VPN server
        "45.134.140.176"     # Another VPN
    ]
    
    print(f"\n{Colors.BLUE}TESTING COMMON VPN IPs{Colors.END}")
    print(f"{Colors.YELLOW}Testing {len(common_vpn_ips)} IPs...{Colors.END}")
    
    for ip in common_vpn_ips:
        print(f"\n{'='*50}")
        print(f"{Colors.BOLD}Testing: {ip}{Colors.END}")
        
        locations = get_location_data(ip)
        if locations:
            vpn_info = detect_vpn_proxy(ip)
            is_vpn, org = vpn_info
            
            status = f"{Colors.RED}VPN" if is_vpn else f"{Colors.GREEN}Normal"
            print(f"   Status: {status}{Colors.END}")
            print(f"   Location: {locations[0].get('city', 'Unknown')}, {locations[0].get('country', 'Unknown')}")
    
    input(f"\n{Colors.YELLOW}Press Enter to continue...{Colors.END}")

# =============== MAIN ===============
if __name__ == "__main__":
    try:
        import requests
        main_menu()
    except ImportError:
        print("Error: 'requests' module not found!")
        print("Install with: pip install requests")
        sys.exit(1)
EOF

    chmod +x "vpn_location_checker.py"
    print_success "Main script created: vpn_location_checker.py"
}

# Create launcher script
create_launcher() {
    print_info "Creating launcher script..."
    
    cat > "run_checker.sh" << 'EOF'
#!/bin/bash

# VPN Location Checker Launcher

echo "========================================"
echo "   VPN LOCATION CHECKER v5.0"
echo "========================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo -e "${RED}Error: Virtual environment not found!${NC}"
    echo "Please run the installer first:"
    echo "  ./install_location_checker.sh"
    exit 1
fi

# Activate virtual environment
source venv/bin/activate

# Check if requests is installed
if ! python3 -c "import requests" &>/dev/null; then
    echo -e "${YELLOW}Installing required packages...${NC}"
    pip install requests beautifulsoup4 lxml
fi

# Run the main script
python3 vpn_location_checker.py

# Deactivate virtual environment
deactivate
EOF

    chmod +x "run_checker.sh"
    print_success "Launcher created: run_checker.sh"
}

# Create test script for VPN
create_vpn_test() {
    print_info "Creating VPN test script..."
    
    cat > "test_vpn.sh" << 'EOF'
#!/bin/bash

# Test various VPN locations

echo "🌍 VPN LOCATION TEST SCRIPT"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Test IPs from different countries
declare -A TEST_IPS=(
    ["USA (Google)"]="8.8.8.8"
    ["USA (Cloudflare)"]="1.1.1.1"
    ["UK (BBC)"]="151.101.0.81"
    ["Germany"]="88.198.26.2"
    ["Japan"]="210.155.0.1"
    ["Australia"]="139.130.4.5"
    ["Russia"]="77.88.8.8"
    ["India"]="164.100.10.10"
    ["Brazil"]="200.221.11.100"
    ["South Africa"]="196.43.0.18"
)

echo -e "${BLUE}Testing IPs from different countries:${NC}"
echo ""

for country in "${!TEST_IPS[@]}"; do
    ip=${TEST_IPS[$country]}
    echo -e "${YELLOW}${country}:${NC} $ip"
    
    # Quick check
    if command -v curl &>/dev/null; then
        location=$(curl -s "http://ip-api.com/json/$ip" | grep -o '"city":"[^"]*' | cut -d'"' -f4)
        country_code=$(curl -s "http://ip-api.com/json/$ip" | grep -o '"countryCode":"[^"]*' | cut -d'"' -f4)
        
        if [ -n "$location" ]; then
            echo -e "  ${GREEN}✓ $location ($country_code)${NC}"
        else
            echo -e "  ${RED}✗ No data${NC}"
        fi
    fi
    echo ""
done

echo "========================================"
echo "To test with your VPN:"
echo "1. Connect to VPN"
echo "2. Run: ./run_checker.sh"
echo "3. Select option 2 (Check current IP)"
echo "========================================"
EOF

    chmod +x "test_vpn.sh"
    print_success "VPN test script created: test_vpn.sh"
}

# Main installation
main() {
    print_info "Starting installation..."
    
    # Check if Kali
    if detect_kali; then
        print_success "Kali Linux detected"
    else
        print_warning "Non-Kali system detected, using generic setup"
    fi
    
    # Setup Python environment
    setup_python_env
    
    # Install packages
    install_packages
    
    # Create scripts
    create_main_script
    create_launcher
    create_vpn_test
    
    # Final instructions
    print_success "Installation completed successfully!"
    echo ""
    echo "========================================"
    echo "   USAGE INSTRUCTIONS:"
    echo "========================================"
    echo ""
    echo "1. Run the checker:"
    echo "   $ ./run_checker.sh"
    echo ""
    echo "2. Test VPN locations:"
    echo "   $ ./test_vpn.sh"
    echo ""
    echo "3. Manual run:"
    echo "   $ source venv/bin/activate"
    echo "   $ python3 vpn_location_checker.py"
    echo "   $ deactivate"
    echo ""
    echo "========================================"
    echo "   FEATURES:"
    echo "========================================"
    echo "✓ Check any IP address"
    echo "✓ Detect VPN/Proxy"
    echo "✓ Village/City level details"
    echo "✓ Multiple API sources"
    echo "✓ Network information"
    echo "✓ Bulk IP checking"
    echo "✓ Auto virtual environment"
    echo ""
    
    # Ask to run
    read -p "Run checker now? (y/n): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ./run_checker.sh
    fi
}

# Run main
main

#!/bin/bash
# filename: multi_port_scanner.sh

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Settings
THREADS=100
TIMEOUT=1
OUTPUT_DIR="$HOME/port_scans"
mkdir -p "$OUTPUT_DIR"
REPORT_FILE="$OUTPUT_DIR/port_scan_$(date +%Y%m%d_%H%M%S).txt"
CSV_FILE="$OUTPUT_DIR/port_scan_$(date +%Y%m%d_%H%M%S).csv"

# Function to display banner
show_banner() {
    clear
    echo -e "${CYAN}╔═══════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║      Multi-threaded Port Scanner v2.0        ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function to get service name
get_service_name() {
    local port=$1
    
    case $port in
        20) echo "FTP-data" ;;
        21) echo "FTP" ;;
        22) echo "SSH" ;;
        23) echo "Telnet" ;;
        25) echo "SMTP" ;;
        53) echo "DNS" ;;
        80) echo "HTTP" ;;
        110) echo "POP3" ;;
        111) echo "RPCbind" ;;
        135) echo "MSRPC" ;;
        139) echo "NetBIOS" ;;
        143) echo "IMAP" ;;
        443) echo "HTTPS" ;;
        445) echo "SMB" ;;
        993) echo "IMAPS" ;;
        995) echo "POP3S" ;;
        1723) echo "PPTP" ;;
        3306) echo "MySQL" ;;
        3389) echo "RDP" ;;
        5432) echo "PostgreSQL" ;;
        5900) echo "VNC" ;;
        6379) echo "Redis" ;;
        8080) echo "HTTP-Alt" ;;
        8443) echo "HTTPS-Alt" ;;
        27017) echo "MongoDB" ;;
        *) echo "Unknown" ;;
    esac
}

# Function to scan a single port on a target
scan_port() {
    local target=$1
    local port=$2
    
    timeout $TIMEOUT bash -c "echo >/dev/tcp/$target/$port" 2>/dev/null
    return $?
}

# Function to scan a single target
scan_target() {
    local target=$1
    local ports=(${@:2})
    local results=()
    
    for port in "${ports[@]}"; do
        if scan_port "$target" "$port"; then
            service=$(get_service_name "$port")
            echo -e "${GREEN}[OPEN]${NC} $target:$port ($service)"
            results+=("$port:$service")
        fi
    done
    
    # Save results
    if [ ${#results[@]} -gt 0 ]; then
        echo "$target: ${results[*]}" >> "$REPORT_FILE"
        for result in "${results[@]}"; do
            echo "$target,$result" >> "$CSV_FILE"
        done
    fi
}

# Function to scan from a file
scan_from_file() {
    local target_file=$1
    local ports=(${@:2})
    
    if [ ! -f "$target_file" ]; then
        echo -e "${RED}❌ File $target_file does not exist${NC}"
        return
    fi
    
    echo -e "${YELLOW}📋 Scanning targets from file $target_file${NC}"
    echo "────────────────────────────────────────────────"
    
    # Read line by line
    while read target; do
        [ -z "$target" ] && continue
        [[ "$target" =~ ^# ]] && continue
        
        scan_target "$target" "${ports[@]}" &
        
        # Control number of threads
        while [ $(jobs -r | wc -l) -ge $THREADS ]; do
            sleep 0.1
        done
    done < "$target_file"
    
    wait
    echo -e "\n${GREEN}✅ Scan completed. Results saved to $REPORT_FILE and $CSV_FILE${NC}"
}

# Function to scan an IP range
scan_ip_range() {
    local network=$1
    local start=$2
    local end=$3
    local ports=(${@:4})
    
    echo -e "${YELLOW}🌐 Scanning range $network.$start-$network.$end${NC}"
    echo "────────────────────────────────────────────────"
    
    for i in $(seq $start $end); do
        target="$network.$i"
        scan_target "$target" "${ports[@]}" &
        
        # Control number of threads
        while [ $(jobs -r | wc -l) -ge $THREADS ]; do
            sleep 0.1
        done
    done
    
    wait
    echo -e "\n${GREEN}✅ Range scan completed.${NC}"
}

# Function to scan common ports
scan_common_ports() {
    local targets=($@)
    local common_ports=(21 22 23 25 53 80 110 111 135 139 143 443 445 993 995 1723 3306 3389 5900 8080 8443)
    
    echo -e "${BLUE}🔍 Scanning common ports${NC}"
    
    for target in "${targets[@]}"; do
        scan_target "$target" "${common_ports[@]}" &
    done
    wait
}

# Function to show results
show_results() {
    if [ -f "$REPORT_FILE" ]; then
        echo -e "\n${CYAN}📊 Scan results:${NC}"
        cat "$REPORT_FILE"
    else
        echo "No results found"
    fi
}

# Function to create sample target file
create_sample_targets() {
    cat > targets.txt << 'EOF'
# List of targets to scan
# You can enter IPs or domains

192.168.1.1
192.168.1.10
192.168.1.100
google.com
github.com
8.8.8.8
EOF
    echo -e "${GREEN}✅ targets.txt file created${NC}"
}

# Main menu
main() {
    show_banner
    
    echo "1) Scan from file"
    echo "2) Scan IP range"
    echo "3) Scan single target"
    echo "4) Scan common ports"
    echo "5) Show results"
    echo "6) Create sample target file"
    echo "7) Settings"
    echo "8) Exit"
    
    read -p "Choice: " choice
    
    case $choice in
        1)
            read -p "Target file [targets.txt]: " target_file
            target_file=${target_file:-targets.txt}
            
            if [ ! -f "$target_file" ]; then
                echo -e "${YELLOW}⚠️ File does not exist. Please create it first.${NC}"
                create_sample_targets
                target_file="targets.txt"
            fi
            
            read -p "Ports (e.g., 22,80,443): " port_list
            IFS=',' read -ra PORTS <<< "$port_list"
            scan_from_file "$target_file" "${PORTS[@]}"
            ;;
        2)
            read -p "Network (e.g., 192.168.1): " network
            read -p "Start: " start
            read -p "End: " end
            read -p "Ports (e.g., 22,80,443): " port_list
            IFS=',' read -ra PORTS <<< "$port_list"
            scan_ip_range "$network" "$start" "$end" "${PORTS[@]}"
            ;;
        3)
            read -p "Target: " target
            read -p "Ports: " port_list
            IFS=',' read -ra PORTS <<< "$port_list"
            scan_target "$target" "${PORTS[@]}"
            ;;
        4)
            read -p "Targets (space separated): " -a targets
            scan_common_ports "${targets[@]}"
            ;;
        5) show_results ;;
        6) create_sample_targets ;;
        7)
            read -p "Threads [$THREADS]: " new_threads
            THREADS=${new_threads:-$THREADS}
            read -p "Timeout [$TIMEOUT]: " new_timeout
            TIMEOUT=${new_timeout:-$TIMEOUT}
            echo -e "${GREEN}✅ Settings updated${NC}"
            ;;
        8) exit 0 ;;
        *) echo -e "${RED}❌ Invalid option${NC}" ;;
    esac
}

# Run
main
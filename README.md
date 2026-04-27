Here's a comprehensive English README for your multi-threaded port scanner script, following the same style as before – with security warnings, detailed features, and your contact information.

---

# Multi‑Threaded Port Scanner

> **High‑speed TCP port scanner with service detection and multi‑target support**  
> *Version 2.0 – For authorised security assessments only*

![Bash](https://img.shields.io/badge/shell-bash-green?logo=gnu-bash)
![License](https://img.shields.io/badge/license-MIT-blue)
![Threads](https://img.shields.io/badge/threads-up--to--255-orange)

---

## 📖 Description

**Multi‑Threaded Port Scanner** is a fast, lightweight Bash script that scans TCP ports on single hosts, IP ranges, or lists of targets read from a file. It uses parallel background jobs to achieve high scan speeds (up to 255 concurrent threads) and includes a built‑in service mapping for common ports (SSH, HTTP, MySQL, RDP, etc.). Results are saved in both human‑readable text and CSV format for further analysis.

Designed for penetration testers, system administrators, and network engineers, this tool helps quickly identify open ports and running services without requiring Nmap or other heavy dependencies – it only needs pure Bash and standard Linux utilities.

> ⚠️ **IMPORTANT – LEGAL & ETHICAL USE ONLY**  
> This tool is intended **exclusively** for:
> - Security assessments on systems you **own** or have **written permission** to test.
> - Network troubleshooting and inventory on your own infrastructure.
> - Educational purposes in a controlled lab environment.  
> **Unauthorised port scanning** may be considered illegal in many jurisdictions (e.g., Computer Fraud and Abuse Act in the US, Computer Misuse Act in the UK). The author assumes **no liability** for any misuse. **You have been warned.**

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Multi‑threaded scanning** | Up to 255 concurrent threads – adjustable at runtime |
| **Single target scan** | Scan specific ports on one IP or domain |
| **IP range scan** | Scan a consecutive range (e.g., 192.168.1.1–254) |
| **File‑based scanning** | Provide a list of targets (IPs or domains, one per line) |
| **Common ports preset** | Quick scan of 22 most frequently used ports |
| **Service detection** | Maps port numbers to service names (SSH, HTTP, MySQL, etc.) |
| **Configurable timeout** | Set connection timeout per port (default 1 second) |
| **Output formats** | Plain text report + structured CSV file |
| **Sample target file** | Generate example `targets.txt` with one command |
| **Persistent settings** | Thread count and timeout stored for the session |
| **Colour output** | Clear visual feedback (open ports in green) |

---

## 📋 Requirements

- **Linux** (or WSL, or any system with Bash and `/dev/tcp` support)
- **Bash** 4.0+ (most distributions)
- **Common utilities**: `timeout`, `seq`, `sleep`, `mkdir`, `cat`, `sed`, `grep`

No additional software (like Nmap or Python) is required – the script uses Bash’s built‑in `/dev/tcp` pseudo‑device.

> **Note:** Some systems may block `/dev/tcp` in restricted shells. If you encounter issues, run the script with `/bin/bash` (not `sh`).

---

## 🚀 Installation

```bash
# Clone the repository
git clone https://github.com/AlirezaRahi/multi-port-scanner.git
cd multi-port-scanner

# Make the script executable
chmod +x multi_port_scanner.sh

# Run it
./multi_port_scanner.sh
```

Or download the script directly:

```bash
wget https://raw.githubusercontent.com/AlirezaRahi/multi-port-scanner/main/multi_port_scanner.sh
chmod +x multi_port_scanner.sh
```

---

## 🛠️ Usage

Run the script – you will see an interactive menu:

```
╔═══════════════════════════════════════════════╗
║      Multi-threaded Port Scanner v2.0        ║
╚═══════════════════════════════════════════════╝

1) Scan from file
2) Scan IP range
3) Scan single target
4) Scan common ports
5) Show results
6) Create sample target file
7) Settings
8) Exit
```

### Example 1: Scan a single host

```
Choice: 3
Target: scanme.nmap.org
Ports: 22,80,443,8080
```

Output:
```
[OPEN] scanme.nmap.org:22 (SSH)
[OPEN] scanme.nmap.org:80 (HTTP)
[OPEN] scanme.nmap.org:443 (HTTPS)
```

### Example 2: Scan an IP range

```
Choice: 2
Network (e.g., 192.168.1): 10.0.0
Start: 1
End: 30
Ports: 22,3389
```

Scans `10.0.0.1` through `10.0.0.30` for ports 22 and 3389.

### Example 3: Scan from a file

First, create a file called `targets.txt` (use option 6 to generate a sample) with content like:

```
192.168.1.1
192.168.1.10
google.com
8.8.8.8
```

Then:

```
Choice: 1
Target file [targets.txt]: targets.txt
Ports (e.g., 22,80,443): 80,443
```

### Example 4: Scan common ports

```
Choice: 4
Targets (space separated): 192.168.1.1 192.168.1.2 google.com
```

This scans all 22 common ports on each target.

### Adjust settings

```
Choice: 7
Threads [100]: 200
Timeout [1]: 2
```

Increase threads for faster scanning (but be careful on networks with IDS/IPS). Increase timeout for slow or remote targets.

---

## 📁 Output

Results are saved in `~/port_scans/` with timestamps:

- `port_scan_YYYYMMDD_HHMMSS.txt` – human‑readable format:
  ```
  192.168.1.1: 22:SSH 80:HTTP 443:HTTPS
  google.com: 80:HTTP 443:HTTPS
  ```

- `port_scan_YYYYMMDD_HHMMSS.csv` – comma‑separated, one line per open port:
  ```
  192.168.1.1,22,SSH
  192.168.1.1,80,HTTP
  google.com,443,HTTPS
  ```

Use the CSV file for further processing in spreadsheets or scripts.

---

## 🔧 How It Works

The script uses Bash’s built‑in `/dev/tcp` pseudo‑device to attempt a TCP connection:

```bash
echo >/dev/tcp/$target/$port
```

If the connection succeeds, the port is considered open. The `timeout` command ensures the script does not hang on filtered ports. Parallelism is achieved by launching each `scan_target` as a background job (`&`) and limiting the number of concurrent jobs with a simple counter based on `jobs -r`.

---

## ⚠️ Legal & Security Disclaimer

**Read carefully before using.**

- This software is provided **“AS IS”** without warranty of any kind.
- You **must** obtain written authorisation from the owner of any system or network you scan.
- Port scanning without permission may:
  - Violate your ISP’s acceptable use policy.
  - Trigger intrusion detection systems (IDS/IPS) and get you blocked.
  - Be illegal under laws such as the **Computer Fraud and Abuse Act (CFAA, USA)**, **Computer Misuse Act (UK)**, or similar legislation in other countries.
- The author (**Alireza Rahi**) does **not** condone malicious or unauthorised scanning. Any illegal use is the **sole responsibility** of the user.
- If you cannot accept these terms, **do not download or use this tool**.

> 🛡️ **Scan only your own systems or those for which you have explicit, written permission.**

---

## 🐞 Troubleshooting

| Problem | Solution |
|---------|----------|
| `timeout: command not found` | Install GNU coreutils (`sudo apt install coreutils`). The script requires `timeout`. |
| `/dev/tcp` not working | Ensure you are running with `/bin/bash`, not `dash` or `sh`. Use `bash multi_port_scanner.sh`. |
| Too many open files error | Reduce the number of threads (`Settings` → `Threads`). |
| Scan is very slow | Increase thread count and reduce timeout. But be aware of network/rate limiting. |
| No results even though ports are open | Some firewalls reset or drop connections without rejecting. Try increasing timeout or using a different scanner (like Nmap). |
| Permission denied | You don’t need root for TCP connect scans, but some systems restrict outgoing raw sockets. Run as normal user. |

---

## 📊 Comparison with Nmap

| Feature | This Script | Nmap |
|---------|-------------|------|
| Speed | Moderate (threads) | Very high (optimised) |
| Port range | Only explicit list | Full ranges (e.g., 1-65535) |
| OS detection | No | Yes |
| Version detection | No | Yes |
| Scripting engine | No | Yes |
| Dependencies | None (Bash only) | Requires Nmap installation |
| Output formats | TXT, CSV | TXT, XML, grepable, etc. |

This script is ideal for quick checks on known ports when Nmap is not available or when you want a lightweight solution.

---

## 📜 License

This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.

---

## 📞 Contact

**Alireza Rahi**  
- 📧 Email: [alireza.rahi@outlook.com](mailto:alireza.rahi@outlook.com)  
- 💼 LinkedIn: [Alireza Rahi](https://www.linkedin.com/in/alireza-rahi-6938b4154/)  
- 💻 GitHub: [AlirezaRahi](https://github.com/AlirezaRahi)  
- 🎓 ORCID: [0009-0001-3466-170X](https://orcid.org/0009-0001-3466-170X)

Pull requests and issues are welcome – but only for legitimate improvements and defensive security use.

---

**Happy (authorised) scanning!** 🔍
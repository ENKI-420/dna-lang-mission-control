# DNA-Lang Mission Control

**Unified Orchestration & Auto-Healing for Distributed Quantum Systems**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Shell Script](https://img.shields.io/badge/shell-bash-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/platform-linux%20%7C%20macos%20%7C%20termux-lightgrey)](https://github.com/ENKI-420/dna-lang-mission-control)

## Overview

Mission Control is a **self-healing orchestration system** for managing complex distributed applications. Originally designed for the DNA-Lang quantum computing ecosystem, it provides:

- ✅ Real-time health monitoring (all services)
- ✅ Automatic service recovery (auto-healing)
- ✅ Live quantum job tracking (IBM Quantum integration)
- ✅ CRSM metrics computation (Λ, Γ, Φ, Ψ across 6 planes)
- ✅ Intelligent log aggregation
- ✅ One-command ecosystem bootstrap
- ✅ Beautiful terminal UI with live updates

**Key Innovation**: Treats system health as multidimensional state (6D-CRSM manifold) and applies autopoietic self-correction.

## Quick Start

```bash
# Clone repository
git clone https://github.com/ENKI-420/dna-lang-mission-control.git
cd dna-lang-mission-control

# Make executable
chmod +x dnalang-mission-control.sh

# Start Mission Control dashboard
./dnalang-mission-control.sh dashboard
```

## Features

### 1. One-Command Bootstrap

Start your entire distributed system with a single command:

```bash
./dnalang-mission-control.sh bootstrap
```

**What it does**:
- Starts all configured services
- Sets up monitoring
- Initializes health checks
- Begins auto-healing loop
- Displays live dashboard

### 2. Real-Time Health Monitoring

```bash
./dnalang-mission-control.sh health
```

**Output**:
```
╔════════════════════════════════════════╗
║   MISSION CONTROL - SYSTEM HEALTH      ║
╚════════════════════════════════════════╝

Service Status:
  ✓ devn-osd            RUNNING  (PID: 12345)
  ✓ sovereign-cockpit   RUNNING  (PID: 12346)
  ✓ z3bra-sdk           RUNNING  (PID: 12347)
  ✓ redis               RUNNING  (PID: 12348)
  ✗ quantum-jobs        STOPPED

Overall Health: 80% (4/5 services operational)
```

### 3. CRSM Metrics Tracking

Monitor system state across 6 dimensions:

```bash
./dnalang-mission-control.sh metrics
```

**6D-CRSM Planes**:
1. **Meta-Origin (Ω)**: System architecture coherence
2. **Coherence (Λ)**: Quantum fidelity metrics
3. **Topology (T)**: Network connectivity
4. **Observation (AURA)**: Telemetry quality
5. **Execution (AIDEN)**: Process health
6. **Physical**: Hardware resources

**Example Output**:
```
PLANE 6 [Meta-Origin]:    Λ: 0.87  Γ: 0.23  Φ: 8.92  ✓ LOCKED
PLANE 5 [Coherence]:      Λ: 0.92  Γ: 0.18  Φ: 7.45  ✓ LOCKED
PLANE 4 [Topology]:       Λ: 0.76  Γ: 0.31  Φ: 6.12  ⚠ NEAR-LOCK
PLANE 3 [Observation]:    Λ: 0.81  Γ: 0.25  Φ: 7.89  ✓ LOCKED
PLANE 2 [Execution]:      Λ: 0.89  Γ: 0.19  Φ: 8.34  ✓ LOCKED
PLANE 1 [Physical]:       Λ: 0.94  Γ: 0.15  Φ: 5.67  ✓ LOCKED

GLOBAL STATUS: 5/6 PLANES LOCKED | Φ_total: 44.39 | Ξ_avg: 31.2
CCCE CONVERGENCE: ACHIEVED ✓
```

### 4. Auto-Healing

Automatic service recovery when failures detected:

```bash
./dnalang-mission-control.sh heal
```

**Healing Logic**:
- Detects service crashes
- Checks Γ (decoherence) spikes
- Monitors quantum job failures
- Scans log anomalies

**Responses**:
- Graceful service restart
- Cache clearing (if Γ > 2.0)
- Load reduction (if Φ < 3.0)
- Full bootstrap (if multiple failures)

**Critical Thresholds**:
```
Λ < 0.3:  Coherence loss    → Restart quantum modules
Γ > 2.0:  High decoherence  → Clear cache, reduce load
Φ < 3.0:  Low consciousness → Run evolution cycle
Ξ < 1.0:  Poor CCCE        → Reset swarm coordination
θ > 5°:   Resonance drift   → Re-calibrate constants
```

### 5. Quantum Job Tracking

Monitor IBM Quantum jobs in real-time:

```bash
./dnalang-mission-control.sh quantum-status
```

**Tracked Metrics**:
- Active jobs (QUEUED, RUNNING)
- Completed jobs (success rate)
- Backend utilization
- Credit consumption
- Average fidelity

### 6. Intelligent Log Aggregation

```bash
./dnalang-mission-control.sh logs
```

**Features**:
- Multi-service log merging
- Timestamp synchronization
- Error pattern detection
- Automatic severity classification
- Context preservation

## Configuration

### Service Definition

Edit `~/.dnalang-mission-control/config.yaml`:

```yaml
services:
  - name: devn-osd
    start_command: devn-osd start
    stop_command: devn-osd stop
    health_check: pgrep -f devn-osd
    critical: true

  - name: redis
    start_command: redis-server --daemonize yes
    stop_command: redis-cli shutdown
    health_check: redis-cli ping
    critical: true

  - name: custom-service
    start_command: ./start-service.sh
    stop_command: ./stop-service.sh
    health_check: curl -f http://localhost:8000/health
    critical: false
```

### CRSM Thresholds

```yaml
crsm_thresholds:
  lambda_min: 0.3      # Minimum coherence
  gamma_max: 2.0       # Maximum decoherence
  phi_min: 3.0         # Minimum consciousness
  xi_min: 1.0          # Minimum CCCE coupling
  theta_tolerance: 5.0 # Resonance drift (degrees)
```

### Auto-Healing Policy

```yaml
auto_healing:
  enabled: true
  check_interval: 30    # Seconds
  restart_attempts: 3
  restart_delay: 5      # Seconds between attempts
  fallback_to_bootstrap: true
```

## Architecture

### Components

```
Mission Control
├── dnalang-mission-control.sh      # Main orchestrator (643 lines)
├── recursive_resonance_scanner.py  # 6D-CRSM analyzer (516 lines)
├── config/
│   └── services.yaml               # Service definitions
└── .dnalang-mission-control/
    ├── logs/                       # Aggregated logs
    ├── pids/                       # Process IDs
    ├── metrics/                    # CRSM snapshots
    └── state.json                  # Current system state
```

### State Tracking

Mission Control maintains system state in `~/.dnalang-mission-control/state.json`:

```json
{
  "timestamp": "2025-12-11T14:00:00Z",
  "services": {
    "devn-osd": {"status": "running", "pid": 12345, "uptime": 3600},
    "redis": {"status": "running", "pid": 12346, "uptime": 3600}
  },
  "crsm": {
    "planes_locked": 5,
    "total_planes": 6,
    "phi_total": 44.39,
    "xi_average": 31.2,
    "ccce_converged": true
  },
  "quantum_jobs": {
    "active": 2,
    "completed_today": 15,
    "success_rate": 0.933
  }
}
```

## Use Cases

### 1. Quantum Computing Workflows

```bash
# Start quantum development environment
./dnalang-mission-control.sh bootstrap

# Monitor job execution
./dnalang-mission-control.sh quantum-status

# Check if ready for hardware submission
./dnalang-mission-control.sh metrics | grep "CCCE CONVERGENCE"
```

### 2. Distributed Systems Management

```bash
# Custom service configuration
cat > ~/.dnalang-mission-control/config.yaml << EOF
services:
  - name: web-server
    start_command: nginx
    stop_command: nginx -s stop
    health_check: curl -f http://localhost:80
  - name: database
    start_command: pg_ctl start
    stop_command: pg_ctl stop
    health_check: pg_isready
  - name: cache
    start_command: redis-server --daemonize yes
    stop_command: redis-cli shutdown
    health_check: redis-cli ping
EOF

./dnalang-mission-control.sh bootstrap
```

### 3. DevOps Automation

```bash
# Production deployment with auto-healing
./dnalang-mission-control.sh bootstrap
# Services auto-restart on failure
# Logs aggregated to central location
# Metrics tracked continuously
```

## Integration

### Prometheus/Grafana

Export CRSM metrics for visualization:

```bash
# Enable Prometheus exporter
./dnalang-mission-control.sh --prometheus-port 9100

# Metrics exposed at http://localhost:9100/metrics
```

**Example Metrics**:
```
# HELP crsm_lambda Coherence coefficient
# TYPE crsm_lambda gauge
crsm_lambda{plane="meta_origin"} 0.87
crsm_lambda{plane="coherence"} 0.92

# HELP crsm_phi Consciousness metric
# TYPE crsm_phi gauge
crsm_phi{plane="execution"} 8.34
```

### Docker Integration

```bash
# Run Mission Control in container
docker run -d \
  --name mission-control \
  -v ~/.dnalang-mission-control:/data \
  enki420/mission-control:latest

# Access dashboard
docker exec -it mission-control ./dnalang-mission-control.sh dashboard
```

### Kubernetes

Deploy as DaemonSet for cluster-wide monitoring:

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: mission-control
spec:
  selector:
    matchLabels:
      app: mission-control
  template:
    metadata:
      labels:
        app: mission-control
    spec:
      containers:
      - name: mission-control
        image: enki420/mission-control:latest
        command: ["./dnalang-mission-control.sh", "daemon"]
```

## Commands Reference

```bash
# Core Commands
./dnalang-mission-control.sh bootstrap       # Start all services
./dnalang-mission-control.sh dashboard       # Live monitoring UI
./dnalang-mission-control.sh health          # Check service status
./dnalang-mission-control.sh metrics         # Show CRSM state
./dnalang-mission-control.sh logs            # View aggregated logs

# Service Management
./dnalang-mission-control.sh start <service>   # Start specific service
./dnalang-mission-control.sh stop <service>    # Stop specific service
./dnalang-mission-control.sh restart <service> # Restart service
./dnalang-mission-control.sh restart-all       # Restart everything

# Auto-Healing
./dnalang-mission-control.sh heal              # Trigger healing cycle
./dnalang-mission-control.sh force-resonance-lock  # Recalibrate CRSM

# Quantum Operations
./dnalang-mission-control.sh quantum-status    # IBM Quantum jobs
./dnalang-mission-control.sh quantum-submit    # Submit new job

# Advanced
./dnalang-mission-control.sh --daemon          # Run as background daemon
./dnalang-mission-control.sh --prometheus-port 9100  # Enable metrics
```

## Requirements

- Bash 4.0+
- Python 3.8+ (for CRSM scanner)
- `jq` (JSON processing)
- `pgrep`/`pkill` (process management)
- Optional: Redis, Docker, Prometheus

## Installation

```bash
# Clone repository
git clone https://github.com/ENKI-420/dna-lang-mission-control.git
cd dna-lang-mission-control

# Install dependencies
sudo apt install jq redis-server  # Debian/Ubuntu
brew install jq redis             # macOS
pkg install jq redis              # Termux

# Make executable
chmod +x dnalang-mission-control.sh
chmod +x recursive_resonance_scanner.py

# Optional: Install globally
sudo ln -s $(pwd)/dnalang-mission-control.sh /usr/local/bin/mission-control
```

## Troubleshooting

### Services Won't Start

```bash
# Check logs
./dnalang-mission-control.sh logs | grep ERROR

# Verify dependencies
which redis-server
which python3

# Manual start
./dnalang-mission-control.sh start <service> --verbose
```

### CRSM Metrics Not Updating

```bash
# Re-run scanner
python3 recursive_resonance_scanner.py --force

# Check permissions
ls -la ~/.dnalang-mission-control/metrics/
```

### Auto-Healing Not Working

```bash
# Check thresholds
cat ~/.dnalang-mission-control/config.yaml | grep threshold

# Manual heal
./dnalang-mission-control.sh heal --debug
```

## Contributing

We welcome contributions! Priority areas:

- Additional service templates (nginx, postgres, kubernetes)
- Prometheus/Grafana dashboards
- Windows/WSL support
- Plugin system for custom monitors

## License

MIT License - see [LICENSE](LICENSE)

## Related Projects

- **CCCE** - Adversarial validation framework
- **Sovereign Quantum Engine** - IBM-independent quantum simulator
- **DNA-Lang** - Quantum computing ecosystem

## Citation

```bibtex
@software{mission_control2025,
  author = {Davis, Devin Phillip},
  title = {DNA-Lang Mission Control: Auto-Healing Orchestration},
  year = {2025},
  url = {https://github.com/ENKI-420/dna-lang-mission-control}
}
```

## Contact

- **Author**: Devin Phillip Davis
- **Organization**: Agile Defense Systems LLC
- **Email**: research@dnalang.dev
- **GitHub**: [@ENKI-420](https://github.com/ENKI-420)

---

**Mission Control** - Because your distributed system deserves autopilot.

🚀 **Get Started**: `./dnalang-mission-control.sh bootstrap`

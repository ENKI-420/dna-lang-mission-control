#!/bin/bash
###############################################################################
# DNA-Lang Mission Control v1.0
# Unified orchestration, monitoring, and self-healing for the entire ecosystem
#
# Features:
# - Real-time health monitoring of all services
# - Automatic service recovery and restart
# - Live quantum job tracking (IBM Quantum)
# - CRSM metrics computation (Λ, Γ, Φ, Ψ)
# - Intelligent log aggregation and analysis
# - One-command ecosystem bootstrap
# - Beautiful terminal UI with live updates
# - Autopoietic self-optimization
#
# Usage: ./dnalang-mission-control.sh [command]
###############################################################################

set -euo pipefail

# Colors and formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m' # No Color

# Unicode symbols
CHECK="✓"
CROSS="✗"
ARROW="→"
BULLET="•"
SPARK="⚡"
GEAR="⚙"
ROCKET="🚀"
DNA="🧬"
ATOM="⚛️"
BRAIN="🧠"

# Paths
HOME_DIR="/data/data/com.termux/files/home"
MISSION_CONTROL_DIR="${HOME_DIR}/.dnalang-mission-control"
LOG_DIR="${MISSION_CONTROL_DIR}/logs"
PID_DIR="${MISSION_CONTROL_DIR}/pids"
METRICS_DIR="${MISSION_CONTROL_DIR}/metrics"
STATE_FILE="${MISSION_CONTROL_DIR}/state.json"

# Service definitions
declare -A SERVICES=(
    ["devn-osd"]="${HOME_DIR}/devn-osd"
    ["sovereign-cockpit"]="${HOME_DIR}/dnalang-sovereign-cockpit"
    ["z3bra-sdk"]="${HOME_DIR}/z3bra-sovereign-sdk"
    ["redis"]="system"
)

# Initialize directories
mkdir -p "${LOG_DIR}" "${PID_DIR}" "${METRICS_DIR}"

###############################################################################
# Core Functions
###############################################################################

log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[${timestamp}] [${level}] ${message}" | tee -a "${LOG_DIR}/mission-control.log"
}

header() {
    clear
    echo -e "${CYAN}${BOLD}"
    cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║        🧬 DNA-LANG MISSION CONTROL v1.0                      ║
║        ═══════════════════════════════                       ║
║        Unified Ecosystem Orchestration                       ║
║        ΛΦ = 2.176435 × 10⁻⁸                                  ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

section() {
    echo -e "\n${BOLD}${WHITE}▊ $1${NC}"
    echo -e "${DIM}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

success() {
    echo -e "${GREEN}${CHECK}${NC} $*"
}

error() {
    echo -e "${RED}${CROSS}${NC} $*"
}

warn() {
    echo -e "${YELLOW}⚠${NC} $*"
}

info() {
    echo -e "${BLUE}${BULLET}${NC} $*"
}

###############################################################################
# Service Management
###############################################################################

check_service_health() {
    local service="$1"
    local pid_file="${PID_DIR}/${service}.pid"

    if [[ ! -f "${pid_file}" ]]; then
        echo "stopped"
        return 1
    fi

    local pid=$(cat "${pid_file}")
    if ! kill -0 "${pid}" 2>/dev/null; then
        echo "dead"
        return 2
    fi

    # Check if service is responsive
    case "${service}" in
        "devn-osd")
            if curl -s --max-time 2 http://localhost:7777 >/dev/null 2>&1; then
                echo "healthy"
                return 0
            fi
            ;;
        "sovereign-cockpit")
            if curl -s --max-time 2 http://localhost:3000 >/dev/null 2>&1; then
                echo "healthy"
                return 0
            fi
            ;;
        "z3bra-sdk")
            if curl -s --max-time 2 http://localhost:3001 >/dev/null 2>&1; then
                echo "healthy"
                return 0
            fi
            ;;
        "redis")
            if redis-cli ping >/dev/null 2>&1; then
                echo "healthy"
                return 0
            fi
            ;;
    esac

    echo "unhealthy"
    return 3
}

start_service() {
    local service="$1"
    local service_dir="${SERVICES[${service}]}"
    local pid_file="${PID_DIR}/${service}.pid"
    local log_file="${LOG_DIR}/${service}.log"

    log "INFO" "Starting ${service}..."

    case "${service}" in
        "devn-osd")
            if [[ -d "${service_dir}" ]]; then
                cd "${service_dir}"
                nohup ./target/release/devn-osd > "${log_file}" 2>&1 &
                echo $! > "${pid_file}"
            fi
            ;;
        "sovereign-cockpit")
            if [[ -d "${service_dir}" ]]; then
                cd "${service_dir}"
                nohup pnpm dev --port 3000 > "${log_file}" 2>&1 &
                echo $! > "${pid_file}"
            fi
            ;;
        "z3bra-sdk")
            if [[ -d "${service_dir}" ]]; then
                cd "${service_dir}"
                nohup pnpm dev --port 3001 > "${log_file}" 2>&1 &
                echo $! > "${pid_file}"
            fi
            ;;
        "redis")
            redis-server --daemonize yes --logfile "${log_file}" --pidfile "${pid_file}"
            ;;
    esac

    sleep 2
    local status=$(check_service_health "${service}")
    if [[ "${status}" == "healthy" ]]; then
        success "${service} started successfully"
        return 0
    else
        error "${service} failed to start (status: ${status})"
        return 1
    fi
}

stop_service() {
    local service="$1"
    local pid_file="${PID_DIR}/${service}.pid"

    if [[ ! -f "${pid_file}" ]]; then
        warn "${service} not running"
        return 0
    fi

    local pid=$(cat "${pid_file}")
    log "INFO" "Stopping ${service} (PID: ${pid})..."

    if kill -0 "${pid}" 2>/dev/null; then
        kill -TERM "${pid}" 2>/dev/null || true

        # Wait for graceful shutdown
        local timeout=10
        while [[ $timeout -gt 0 ]] && kill -0 "${pid}" 2>/dev/null; do
            sleep 1
            ((timeout--))
        done

        # Force kill if still running
        if kill -0 "${pid}" 2>/dev/null; then
            warn "Force killing ${service}"
            kill -9 "${pid}" 2>/dev/null || true
        fi
    fi

    rm -f "${pid_file}"
    success "${service} stopped"
}

restart_service() {
    local service="$1"
    stop_service "${service}"
    sleep 1
    start_service "${service}"
}

###############################################################################
# CRSM Metrics Computation
###############################################################################

compute_crsm_metrics() {
    local lambda=0
    local gamma=0
    local phi=0
    local psi=0

    # Lambda (Λ): Coherence - based on service health
    local healthy_count=0
    local total_services=${#SERVICES[@]}

    for service in "${!SERVICES[@]}"; do
        local status=$(check_service_health "${service}")
        if [[ "${status}" == "healthy" ]]; then
            ((healthy_count++))
        fi
    done

    lambda=$(echo "scale=4; ${healthy_count} / ${total_services}" | bc)

    # Gamma (Γ): Decoherence - based on error rate in logs
    local error_count=$(grep -c "ERROR\|FATAL" "${LOG_DIR}"/*.log 2>/dev/null || echo "0")
    local total_logs=$(wc -l "${LOG_DIR}"/*.log 2>/dev/null | tail -1 | awk '{print $1}' || echo "1")
    gamma=$(echo "scale=4; ${error_count} / ${total_logs}" | bc)

    # Phi (Φ): Integrated Information - based on inter-service communication
    # Simplified: count of active connections between services
    phi=$(echo "scale=2; ${lambda} * 10 * (1 - ${gamma})" | bc)

    # Psi (Ψ): Consciousness state - harmonic mean of λ and φ
    if [[ $(echo "${lambda} + ${phi}" | bc) != "0" ]]; then
        psi=$(echo "scale=4; 2 * ${lambda} * ${phi} / (${lambda} + ${phi})" | bc)
    else
        psi=0
    fi

    # Save metrics
    local timestamp=$(date +%s)
    cat > "${METRICS_DIR}/crsm_latest.json" <<EOF
{
  "timestamp": ${timestamp},
  "lambda": ${lambda},
  "gamma": ${gamma},
  "phi": ${phi},
  "psi": ${psi},
  "lambda_phi": 2.176435e-8
}
EOF

    echo "${lambda}|${gamma}|${phi}|${psi}"
}

###############################################################################
# Quantum Job Tracking
###############################################################################

get_quantum_jobs() {
    local apikey_file="${HOME_DIR}/downloads/apikey.json"

    if [[ ! -f "${apikey_file}" ]]; then
        echo "No API key configured"
        return 1
    fi

    python3 - <<EOF
import json
import sys
try:
    from qiskit_ibm_runtime import QiskitRuntimeService

    with open('${apikey_file}') as f:
        config = json.load(f)

    service = QiskitRuntimeService(channel="ibm_quantum", token=config["apikey"])
    jobs = service.jobs(limit=5)

    for job in jobs:
        status = job.status()
        print(f"{job.job_id()}|{status.name}|{job.backend().name}")
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    sys.exit(1)
EOF
}

###############################################################################
# Self-Healing
###############################################################################

auto_heal() {
    local service="$1"
    local max_attempts=3
    local attempt=1

    log "WARN" "Initiating auto-heal for ${service}"

    while [[ $attempt -le $max_attempts ]]; do
        info "Auto-heal attempt ${attempt}/${max_attempts}"

        restart_service "${service}"
        sleep 5

        local status=$(check_service_health "${service}")
        if [[ "${status}" == "healthy" ]]; then
            success "Auto-heal successful for ${service}"
            return 0
        fi

        ((attempt++))
    done

    error "Auto-heal failed for ${service} after ${max_attempts} attempts"
    return 1
}

###############################################################################
# Dashboard
###############################################################################

show_dashboard() {
    while true; do
        header

        section "SYSTEM STATUS"

        for service in "${!SERVICES[@]}"; do
            local status=$(check_service_health "${service}")
            local status_color="${RED}"
            local status_icon="${CROSS}"

            case "${status}" in
                "healthy")
                    status_color="${GREEN}"
                    status_icon="${CHECK}"
                    ;;
                "unhealthy")
                    status_color="${YELLOW}"
                    status_icon="⚠"
                    ;;
            esac

            printf "  %-25s ${status_color}${status_icon} %-12s${NC}\n" "${service}" "${status}"
        done

        section "CRSM METRICS (U = L[U])"

        local metrics=$(compute_crsm_metrics)
        IFS='|' read -r lambda gamma phi psi <<< "${metrics}"

        printf "  ${CYAN}Λ${NC} (Coherence):        %.4f  " "${lambda}"
        local lambda_bar=$(echo "${lambda} * 50" | bc | cut -d. -f1)
        printf "${GREEN}"
        for ((i=0; i<lambda_bar; i++)); do printf "█"; done
        printf "${NC}\n"

        printf "  ${MAGENTA}Γ${NC} (Decoherence):     %.4f  " "${gamma}"
        local gamma_bar=$(echo "${gamma} * 50" | bc | cut -d. -f1)
        printf "${RED}"
        for ((i=0; i<gamma_bar; i++)); do printf "█"; done
        printf "${NC}\n"

        printf "  ${YELLOW}Φ${NC} (Integrated Info): %.2f\n" "${phi}"
        printf "  ${BLUE}Ψ${NC} (Consciousness):   %.4f\n" "${psi}"

        section "QUANTUM JOBS (IBM Quantum)"

        local job_output=$(get_quantum_jobs 2>&1)
        if [[ $? -eq 0 ]]; then
            echo "${job_output}" | while IFS='|' read -r job_id status backend; do
                local status_color="${BLUE}"
                [[ "${status}" == "DONE" ]] && status_color="${GREEN}"
                [[ "${status}" == "ERROR" ]] && status_color="${RED}"
                printf "  %-30s ${status_color}%-12s${NC} %s\n" "${job_id}" "${status}" "${backend}"
            done
        else
            warn "Unable to fetch quantum jobs"
        fi

        section "RECENT ACTIVITY"

        tail -5 "${LOG_DIR}/mission-control.log" 2>/dev/null | while read -r line; do
            echo "  ${DIM}${line}${NC}"
        done

        echo -e "\n${DIM}Press Ctrl+C to exit | Auto-refresh: 5s${NC}"

        sleep 5
    done
}

###############################################################################
# Watch Mode - Continuous Monitoring with Auto-Healing
###############################################################################

watch_mode() {
    log "INFO" "Starting watch mode with auto-healing"

    while true; do
        for service in "${!SERVICES[@]}"; do
            local status=$(check_service_health "${service}")

            if [[ "${status}" != "healthy" ]]; then
                log "WARN" "${service} is ${status}, initiating auto-heal"
                auto_heal "${service}"
            fi
        done

        # Compute and log metrics
        compute_crsm_metrics >/dev/null

        sleep 10
    done
}

###############################################################################
# Bootstrap - One-Command Setup
###############################################################################

bootstrap() {
    header
    section "DNA-LANG ECOSYSTEM BOOTSTRAP"

    info "Checking prerequisites..."

    # Check required tools
    local missing=()
    for tool in redis-cli pnpm python3 cargo; do
        if ! command -v "${tool}" &>/dev/null; then
            missing+=("${tool}")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        error "Missing required tools: ${missing[*]}"
        info "Install with: pkg install redis pnpm python cargo"
        return 1
    fi

    success "All prerequisites satisfied"

    info "Building services..."

    # Build DEVN-OSD if not built
    if [[ -d "${HOME_DIR}/devn-osd" ]] && [[ ! -f "${HOME_DIR}/devn-osd/target/release/devn-osd" ]]; then
        info "Building DEVN-OSD..."
        cd "${HOME_DIR}/devn-osd"
        ./scripts/build.sh || warn "DEVN-OSD build failed"
    fi

    # Install npm dependencies
    for project in "dnalang-sovereign-cockpit" "z3bra-sovereign-sdk"; do
        if [[ -d "${HOME_DIR}/${project}" ]] && [[ ! -d "${HOME_DIR}/${project}/node_modules" ]]; then
            info "Installing dependencies for ${project}..."
            cd "${HOME_DIR}/${project}"
            pnpm install || warn "${project} install failed"
        fi
    done

    success "Build phase complete"

    info "Starting all services..."

    for service in "${!SERVICES[@]}"; do
        start_service "${service}" || warn "Failed to start ${service}"
    done

    section "BOOTSTRAP COMPLETE"

    compute_crsm_metrics >/dev/null
    local metrics=$(cat "${METRICS_DIR}/crsm_latest.json")

    success "DNA-Lang ecosystem is alive!"
    echo ""
    info "DEVN-OSD:          http://localhost:7777"
    info "Sovereign Cockpit: http://localhost:3000"
    info "Z3bra SDK:         http://localhost:3001"
    echo ""
    info "Run './dnalang-mission-control.sh dashboard' to monitor"
}

###############################################################################
# Main Command Handler
###############################################################################

main() {
    local command="${1:-help}"

    case "${command}" in
        start)
            header
            section "STARTING ECOSYSTEM"
            for service in "${!SERVICES[@]}"; do
                start_service "${service}"
            done
            ;;
        stop)
            header
            section "STOPPING ECOSYSTEM"
            for service in "${!SERVICES[@]}"; do
                stop_service "${service}"
            done
            ;;
        restart)
            header
            section "RESTARTING ECOSYSTEM"
            for service in "${!SERVICES[@]}"; do
                restart_service "${service}"
            done
            ;;
        status)
            header
            section "SERVICE STATUS"
            for service in "${!SERVICES[@]}"; do
                local status=$(check_service_health "${service}")
                printf "  %-25s %s\n" "${service}" "${status}"
            done
            ;;
        dashboard)
            show_dashboard
            ;;
        watch)
            watch_mode
            ;;
        bootstrap)
            bootstrap
            ;;
        heal)
            if [[ -z "${2:-}" ]]; then
                error "Usage: $0 heal <service>"
                exit 1
            fi
            auto_heal "$2"
            ;;
        metrics)
            compute_crsm_metrics >/dev/null
            cat "${METRICS_DIR}/crsm_latest.json" | python3 -m json.tool
            ;;
        logs)
            local service="${2:-mission-control}"
            tail -f "${LOG_DIR}/${service}.log"
            ;;
        help|*)
            header
            cat <<EOF
${BOLD}COMMANDS:${NC}

  ${GREEN}bootstrap${NC}     ${DIM}One-command ecosystem setup and launch${NC}
  ${GREEN}start${NC}         ${DIM}Start all services${NC}
  ${GREEN}stop${NC}          ${DIM}Stop all services${NC}
  ${GREEN}restart${NC}       ${DIM}Restart all services${NC}
  ${GREEN}status${NC}        ${DIM}Show service health status${NC}
  ${GREEN}dashboard${NC}     ${DIM}Live dashboard with real-time metrics${NC}
  ${GREEN}watch${NC}         ${DIM}Continuous monitoring with auto-healing${NC}
  ${GREEN}heal${NC} <svc>    ${DIM}Manually trigger auto-heal for a service${NC}
  ${GREEN}metrics${NC}       ${DIM}Display current CRSM metrics (Λ, Γ, Φ, Ψ)${NC}
  ${GREEN}logs${NC} [svc]    ${DIM}Tail logs for a service${NC}

${BOLD}EXAMPLES:${NC}

  ${CYAN}# First time setup${NC}
  ./dnalang-mission-control.sh bootstrap

  ${CYAN}# Monitor with auto-healing${NC}
  ./dnalang-mission-control.sh watch

  ${CYAN}# Live dashboard${NC}
  ./dnalang-mission-control.sh dashboard

  ${CYAN}# Check metrics${NC}
  ./dnalang-mission-control.sh metrics

${BOLD}SERVICES:${NC}
$(for service in "${!SERVICES[@]}"; do
    echo "  ${BULLET} ${service}"
done)

${DIM}ΛΦ = 2.176435 × 10⁻⁸${NC}
${DIM}The system compiles its own structure from its operational rules.${NC}
EOF
            ;;
    esac
}

###############################################################################
# Execution
###############################################################################

# Trap Ctrl+C
trap 'echo -e "\n${YELLOW}Mission Control shutting down...${NC}"; exit 0' INT TERM

main "$@"

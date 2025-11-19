# linux-admin-lab

A practical Linux administration lab project that showcases skills in:

- User & group management
- System hardening
- Automation with Ansible
- System health & audit reporting
- Backups using systemd services & timers

This repo is designed as a portfolio project for a Linux Administrator / SysAdmin role.

---

## Features

- **Baseline configuration**  
  - Package updates, basic tools, custom MOTD, time sync.

- **User & group management**  
  - Declarative Ansible playbook to create users, set shells, SSH keys, and sudo access.

- **Hardening basics**  
  - SSH config tweaks, password/auth settings, basic sysctl hardening examples.

- **Health check script**  
  - Summarizes CPU, memory, disk, load average, and important services.

- **User audit script**  
  - Lists local users, last login, and simple security-relevant flags.

- **Config backup with systemd**  
  - Backs up /etc into timestamped archives on a schedule.

---

## Project Layout

- `inventory.ini` – Ansible inventory for your test hosts
- `ansible.cfg` – Ansible configuration for this project
- `playbooks/` – Ansible playbooks (baseline, users, hardening)
- `roles/common/` – Common role for baseline config
- `scripts/` – Bash scripts for health checks, user audits, and backups
- `systemd/` – Example service and timer units for backups
- `docs/` – Design notes and admin checklists

---

## Getting Started

1. Clone the repo:
   ```bash
   git clone https://github.com/<your-username>/linux-admin-lab.git
   cd linux-admin-lab
   ```
2. Install Ansible:
    ```bash
    sudo apt install ansible
    ```
    # or
    ```bash
    sudo dnf install ansible
    ```
3. Update `inventory.ini` with your test hosts
4. Run the baseline playbook:
    ```bash
    ansible-playbook -i inventory.ini playbooks/baseline.yml
    ```
5. Apply user management:
    ```bash
    ansible-playbook -i inventory.ini playbooks/users.yml
    ```
6. Apply hardening:
    ```bash
    ansible-playbook -i inventory.ini playbooks/hardening.yml
    ``` 
7. Install scripts and systemd units on a host (example):
    ```bash
    sudo cp scripts/*.sh /usr/local/sbin/
    sudo cp systemd/*.service systemd/*.timer /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable --now backup-conf.timer
    ```

---

## Testing

### Health Check
Run the full system health check:

```bash
sudo health-check.sh
```
### User Audit
User Audit

```bash
sudo user-audit.sh
```
### Manual Config Backup
Trigger a backup on demand:

```bash
sudo backup-conf.sh
```
### Systemd Automation
- Trigger a backup on demand:

Enable the daily backup timer:
```bash
sudo systemctl enable --now backup-conf.timer
```
Verify the timer:
```bash
systemctl list-timers | grep backup-conf
```
Check the last run:
```bash
journalctl -u backup-conf.service --no-pager
```



## Future improvements:
- Integrate log shipping (rsyslog/ journald -> central server)
- Add Prometheus node_exporter integration
- Extend hardening with CIS benchmarks
- Add PKI / certificate automation examples   

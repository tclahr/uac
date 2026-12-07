# Changelog

All notable changes to this project will be documented in this file.

## DEVELOPMENT VERSION

### Highlights

- Failed transfers to S3 (Amazon, Google and IBM), Amazon S3 presigned URL and Azure Storage SAS URL are now retried up to 3 times. Azure Storage SAS URL uploads in blocks retry only the failed block instead of restarting the whole upload.
- S3 transfers (Amazon, Google and IBM) of files larger than 100 MiB now use multipart upload when `curl` is available, so a failed part is retried without restarting the whole upload. The multipart upload is aborted on failure, so no orphan parts are left on the server.
- Failed SFTP transfers are now retried up to 3 times, resuming the partially uploaded file using `reput` (OpenSSH 6.5 or later).
- Updated artifact references: added MITRE ATT&CK (v20) technique references to artifacts that collect evidence of persistence, privilege escalation, defense evasion, credential access, command and control and exfiltration, and to the related logs. Techniques revoked in ATT&CK v20 were replaced (`T1562.001` by `T1685`, `T1562.004` by `T1686`), broken or moved links were updated, and all references are now in a `# References:` block at the end of each artifact file.

### Artifacts

- `files/applications/cloudflared.yaml`: Added collection of Cloudflare Tunnel (cloudflared) configuration files and service logs, and listing of the tunnel credentials files, which are not collected [all].
- `files/applications/meshagent.yaml`: Added collection of MeshCentral agent (MeshAgent) configuration and log files [freebsd, linux, macos].
- `files/applications/mongodb.yaml`, `files/applications/mysql.yaml`, `files/applications/nodejs.yaml`, `files/applications/postgresql.yaml`, `files/applications/redis.yaml`, `files/applications/ruby.yaml`: Added collection of MongoDB, MySQL/MariaDB, Node.js REPL, PostgreSQL, Redis and Ruby (irb) client history files [all].
- `files/applications/ngrok.yaml`: Added collection of ngrok configuration files [all].
- `files/applications/nomachine.yaml`: Added collection of NoMachine server logs and configuration files [linux, macos].
- `files/applications/python.yaml`: Added collection of Python startup hooks (`.pth` files, `sitecustomize.py` and `usercustomize.py`), which run every time the interpreter starts and can be abused for persistence [all].
- `files/applications/screenconnect.yaml`: Added collection of ScreenConnect (ConnectWise Control) client configuration and log files [linux, macos].
- `files/applications/vnc.yaml`: Added collection of VNC server user logs, startup scripts and configuration files. The VNC password file is not collected [all].
- `files/applications/vscode.yaml`: Added collection of VS Code Remote Tunnels state, VS Code Server logs, the list of installed extensions, and VS Code logs and settings [linux, macos].
- `files/applications/zerotier.yaml`: Added collection of ZeroTier network configuration files. The node identity and API token are not collected [freebsd, linux, macos, netbsd, openbsd, solaris].
- `files/logs/cloudlinux.yaml`, `files/logs/litespeed.yaml`: Added collection of CloudLinux LVE/CageFS and LiteSpeed logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/cpanel.yaml`: Added collection of cPanel/WHM logs, EasyApache domain logs and WHM transfer/backup logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/csf_lfd.yaml`: Added collection of ConfigServer CSF, LFD and CXS logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/directadmin.yaml`: Added collection of DirectAdmin, per-domain Apache and CustomBuild logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/exim.yaml`, `files/logs/postfix.yaml`, `files/logs/dovecot.yaml`: Added collection of mail server logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/modsecurity.yaml`, `files/logs/imunify360.yaml`, `files/logs/fail2ban.yaml`: Added collection of WAF and brute-force protection logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/plesk.yaml`: Added collection of Plesk panel and per-domain web server logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/proftpd.yaml`, `files/logs/pureftpd.yaml`, `files/logs/vsftpd.yaml`: Added collection of FTP server logs [linux]. (by [JuggeM](https://github.com/JuggeM))
- `files/logs/wazuh.yaml`: Added collection of Wazuh and OSSEC logs and configuration files. The event archives and the agent key file are not collected [aix, freebsd, linux, macos, netbsd, openbsd, solaris].
- `files/ssh/config.yaml`, `files/ssh/environment.yaml`: Added collection of user SSH client config files and `~/.ssh/environment` files [all].
- `files/system/cloud_init.yaml`: Added collection of cloud-init scripts (per-boot, per-instance, per-once), instance data and semaphore files [freebsd, linux, netbsd, openbsd].
- `files/system/efi.yaml`: Added hashing and collection of the EFI System Partition files (boot loaders and shims) to detect bootkits [linux].
- `files/system/kubernetes.yaml`: Added collection of kubelet configuration files, and K3s and RKE2 auto-deploying manifests, static pod manifests and agent configuration files [linux].
- `files/system/macos_btm.yaml`, `live_response/system/sfltool.yaml`: Added collection of the Background Task Management (BTM) database files and of `sfltool dumpbtm` output, which list login items, launch agents and launch daemons [macos].
- `files/system/macos_emond.yaml`: Added collection of the emond clients directory [macos].
- `files/system/macos_scripting_additions.yaml`: Added collection of AppleScript scripting additions [macos].
- `files/system/macos_security_agent_plugins.yaml`, `live_response/system/security_authorizationdb.yaml`: Added collection of authorization plugins and of the login window authorization rule [macos].
- `files/system/macos_system_extensions.yaml`, `live_response/system/systemextensionsctl.yaml`: Added collection of the system extensions database and list [macos].
- `hash_executables/pam_nss_modules.yaml`: Added hashing of PAM modules and NSS libraries, which are usually not executable and so are not hashed by `hash_executables.yaml` [esxi, freebsd, linux, macos, netbsd, netscaler, solaris].
- `live_response/containers/crictl.yaml`: Added collection of container runtime (CRI) containers, pods and images, and inspection of each container and pod [linux].
- `live_response/containers/kubectl.yaml`: Added collection of Kubernetes nodes, pods, workloads, services, RBAC objects, admission webhooks and events, and of each user's kubeconfig with certificates and tokens omitted [linux].
- `live_response/modifiers/disable_ftrace.yaml`: Added collection of the kernel functions that have ftrace callbacks attached before ftrace is disabled [linux].
- `live_response/network/conntrack.yaml`: Added collection of the connection tracking table using `conntrack`, `/proc/net/nf_conntrack` and, on older kernels, `/proc/net/ip_conntrack` [linux].
- `live_response/network/ip.yaml`: Added collection of detailed link information (tunnel endpoints), all routing tables, policy routing rules and IPsec policies and security associations, with the IPsec keys redacted [linux]. `ip link show` now only runs where `ip -d link show` is not supported (BusyBox, older iproute2), and `ip route show` was replaced by `ip route show table all`, which also includes the main table.
- `live_response/network/iptables.yaml`, `live_response/network/ip6tables.yaml`: Added collection of all tables using `iptables-save -c` and `ip6tables-save -c`, and of the legacy backend rules using `iptables-legacy-save -c` and `ip6tables-legacy-save -c` [linux].
- `live_response/network/netstat.yaml`: Added `netstat -aun` to collect the user and PID of the process owning each socket [solaris], and `netstat -anv -p tcp` and `netstat -anv -p udp` to collect the PID of the process owning each socket [macos].
- `live_response/network/procfs_information.yaml`: Added collection of the network namespace of each process, and of `/proc/<pid>/net/{tcp,tcp6,udp,udp6}` for one process of each distinct network namespace, so sockets from containers are also collected [linux].
- `live_response/network/resolvectl.yaml`: Added collection of systemd-resolved DNS configuration, statistics and DNS cache [linux].
- `live_response/network/rmsock.yaml`: Added collection of process ownership for UDP sockets using `rmsock inpcb` [aix].
- `live_response/network/sockstat.yaml`: Added collection of open sockets [netbsd, netscaler].
- `live_response/network/tailscale.yaml`, `live_response/network/zerotier-cli.yaml`: Added collection of Tailscale and ZeroTier status, peers and networks [all].
- `live_response/network/wg.yaml`: Added collection of WireGuard interfaces and peers. The private keys are not shown [freebsd, linux, macos, netbsd, openbsd].
- `live_response/process/lsof.yaml`: Added collection of open files [netbsd], and `lsof -nPl +L1` to collect open files that have been unlinked (deleted) from the file system [aix, freebsd, linux, macos, netbsd, netscaler, openbsd, solaris].
- `live_response/process/procfs_information.yaml`: Added collection of the path names of the files opened by each process using `/proc/<pid>/path`, which replaces the `/proc/<pid>/cwd` listing, as it does not show the path of the current working directory [solaris].
- `live_response/process/procstat.yaml`: Added collection of file descriptor information for each process [netscaler].
- `live_response/system/aa-status.yaml`: Added collection of AppArmor status and loaded profiles [linux].
- `live_response/system/efibootmgr.yaml`, `live_response/system/efivars.yaml`, `live_response/system/mokutil.yaml`: Added collection of UEFI boot entries, UEFI variables, Secure Boot state and Machine Owner Keys (MOK) [linux].
- `live_response/system/elastic-agent.yaml`, `live_response/system/sentinelctl.yaml`: Added collection of Elastic Agent and SentinelOne agent version and status [linux, macos].
- `live_response/system/ftrace.yaml`: Added collection of ftrace enabled and touched functions, kprobe and uprobe events, registered kprobes, and of the kernel modules found in ftrace `available_filter_functions` and `/proc/kallsyms`, to detect LKM rootkits hooking the kernel or hiding from the module list [linux].
- `live_response/system/getent.yaml`: Added collection of the user accounts and groups from all name service sources (LDAP, SSSD, NIS). The password field is masked [freebsd, linux, netbsd, openbsd, solaris].
- `live_response/system/password_status.yaml`: Added collection of the password status, hash type and password change and expiration dates of each account, without the password hashes [esxi, freebsd, linux, netbsd, netscaler, openbsd, solaris].
- `live_response/system/profiles.yaml`: Added collection of configuration profiles and MDM enrollment status [macos].
- `live_response/system/spctl.yaml`: Added collection of Gatekeeper status [macos].
- `live_response/system/sshd.yaml`: Added collection of the effective sshd configuration (`sshd -T`), and of the per-user configuration when Match blocks are used [esxi, freebsd, linux, macos, netbsd, netscaler, openbsd, solaris].
- `profiles/full.yaml`, `profiles/ir_triage.yaml`, `profiles/offline.yaml`, `profiles/offline_ir_triage.yaml`: Added `files/applications/anydesk.yaml`, `atftp.yaml`, `cloudflared.yaml`, `meshagent.yaml`, `ngrok.yaml`, `nomachine.yaml`, `php.yaml`, `python.yaml`, `rclone.yaml`, `rustdesk.yaml`, `screenconnect.yaml`, `splashtop.yaml`, `sqlite.yaml`, `teamviewer.yaml`, `vnc.yaml`, `vscode.yaml` and `zerotier.yaml`, and `mongodb.yaml`, `mysql.yaml`, `nodejs.yaml`, `postgresql.yaml`, `redis.yaml` and `ruby.yaml` to the triage profiles. Added `hash_executables/pam_nss_modules.yaml` to the `full`, `ir_triage`, `offline` and `offline_ir_triage` profiles.
- `live_response/logs/log_collect.yaml`: Added collection of the macOS Unified Logs into a logarchive using `log collect` [macos]. (by [F9mc](https://github.com/F9mc))
- `webserver/webroot_scripts.yaml`, `webserver/webroot_recent_files.yaml`: Added listing and hashing of server-side scripts in web roots for web shell hunting [linux]. (by [JuggeM](https://github.com/JuggeM))

### Removed Artifacts

- `live_response/network/lsof.yaml`: Removed collection of Internet and UNIX domain socket files [esxi], as ESXi `lsof` ignores all options and outputs the same full list of open files already collected by `live_response/process/lsof.yaml`.

### Fixed

- Fixed the system information banner reporting an incorrect memory size on macOS. It now reads `hw.memsize` instead of the legacy 32-bit `hw.physmem`, which reports incorrect values on systems with more than 2 GiB of RAM. Apple Silicon systems no longer show `@ 0 Mhz`, since `hw.cpufrequency` is not available there. Memory size is now reported in MiB (1024 × 1024 bytes) on all operating systems.
- Fixed `live_response/containers/docker.yaml` and `live_response/containers/podman.yaml` running `network inspect` on container IDs, which always failed with "network not found". Networks are still inspected by the entry that iterates over `network ls`.
- Fixed `live_response/containers/lxc.yaml` running `lxc` (LXD) commands on systems that only have `lxc-ls` (LXC), and the other way around: each entry now checks for its own tool. `lxc network info` now iterates over the networks (`lxc network list`) instead of the instances.
- Fixed `live_response/network/ip6tables.yaml` never running, as its condition checked for a command named `ip6table`. Its output files were also renamed from `iptables_*` to `ip6tables_*`, so they no longer collide with the output of `live_response/network/iptables.yaml`.
- Tar options for reading a file list are now detected at runtime (`-T`, `-I`, `-L` or `-I` after `-cf`), by testing each variant and checking the created package, instead of being chosen by operating system. This fixes packaging on systems where the default `tar` does not match the OS, such as Solaris with GNU tar. The selected option is written to the log.
- Fixed `--azure-storage-sas-url` transfers failing with HTTP 413 (Request Entity Too Large) for output files larger than 5000 MiB. Files larger than 100 MiB are now uploaded in blocks using Put Block and Put Block List.
- Fixed `--s3-provider amazon` and `--s3-provider ibm` transfers failing for output files larger than 5 GiB, the maximum size of a single PUT request.
- Fixed SFTP transfers being reported as successful when the upload failed (e.g. permission denied, disk full), as `sftp` exit status was always 0 when commands were read from stdin. This could lead to the local output file being deleted when `--delete-local-on-successful-transfer` was used.
- Fixed HTTP-based transfers being reported as successful on HTTP errors (e.g. 403, 413) when running in verbose mode, which could lead to the local output file being deleted when `--delete-local-on-successful-transfer` was used.

### Tools

- Updated `avml` to v0.21.0.

# App Store Connect submission details

Prepared on November 4, 2026. Confirm the final app name, price, privacy disclosures and review credentials before submission. This document contains no production administrator credentials.

## App information

| Field | Value |
| --- | --- |
| Product | Probelune |
| iOS Bundle ID | `cn.skstudio.probe.ios` |
| Version / build | `0.1.2` / `2` |
| Suggested SKU | `probelune-app` (keep the SKU of the existing App Store Connect record) |
| Suggested primary category | Utilities |
| Suggested secondary category | Developer Tools |
| App name | Use the name accepted in App Store Connect; earlier names encountered availability conflicts |
| Price | Confirm the final selection; CNY 18 in mainland China was discussed but is not recorded here as a confirmed price |

### Subtitle

Self-hosted service monitoring

### Promotional text

Check server health, latency and availability history. Connect your own Probelune dashboard to manage monitors, handle incidents and investigate network issues.

### Description

Probelune is an open-source service monitoring and network diagnostics app. Connect to your self-hosted Probelune dashboard to follow service health from your iPhone and investigate issues wherever you are.

CHECK SERVICE HEALTH
View health by server and browse individual checks. Filter monitors by TCP, UDP, ICMP, HTTP/HTTPS or DNS, with latency readings and recent availability cells.

EXPLORE AVAILABILITY HISTORY
Review probe results across time windows with configurable cell duration and lookback. Availability and monitoring coverage are shown separately to help distinguish failed checks from missing observations.

MANAGE MONITORS AND ALERTS
Create, edit, pause or archive monitors according to your account permissions. Manage nodes, notification channels and maintenance windows. Review incidents, acknowledge them, add notes or temporarily silence alerts.

INVESTIGATE NETWORK ISSUES
Start remote checks from your phone, follow execution progress, inspect results from each node and share diagnostic evidence.

CONNECT MULTIPLE DASHBOARDS
Save and switch between self-hosted instances. Sign in with a password or a single-use pairing QR code. Credentials use operating-system secure storage, and sessions can be revoked from the dashboard.

A reachable Probelune dashboard and configured probe nodes are required. Monitoring tasks run on server-side probe nodes. Optional native push requires services configured by the deployer.

Probelune is open source under the GPL-3.0-or-later license.

### Keywords

server,network,uptime,latency,alerts,diagnostics,tcp,udp,dns,http,ping,devops

### What's New

Initial release with self-hosted dashboard connections, server health, monitor history and latency, monitor and incident management, and remote network diagnostics.

## Links

| Purpose | URL |
| --- | --- |
| Dashboard and review connection | <https://probe.skstudio.cn> |
| Source code and support | <https://github.com/sihuangtech/probelune-mobile> |
| Privacy policy | Confirm the final public privacy-policy URL before submission; it must be accessible without signing in |

## App review credentials

These are the public, read-only demo credentials documented by the project. Confirm that the deployed demo remains enabled before submission.

| Field | Value |
| --- | --- |
| Dashboard URL | `https://probe.skstudio.cn` |
| Username | `demo` |
| Password | `ProbeluneDemo2026!` |

### Review notes

This app is a mobile client for self-hosted Probelune dashboards and requires a dashboard connection.

On the connection screen, enter <https://probe.skstudio.cn>, then sign in with username demo and password ProbeluneDemo2026!.

This account opens an isolated, read-only demonstration environment with synthetic data. It contains no real server or user information. Reviewers can browse the overview, monitor list, check details, availability history, nodes and incidents. Configuration changes are restricted by the demo account's read-only permissions.

## Encryption declaration

The iOS app configuration sets `ITSAppUsesNonExemptEncryption=false`. For the four encryption options previously presented in App Store Connect, the selected answer was “None of the algorithms mentioned above.” Reassess this declaration if custom encryption is added.

## Privacy disclosures and final checks

Complete App Privacy disclosures according to the actual distribution build, dashboard deployment and third-party SDK behavior. Self-hosting alone does not establish that no data is collected. See `../PRIVACY.md` for implementation details.

Confirm the final app name, copyright owner, support contact, public privacy-policy URL, price and demo-account availability. This document provides submission copy; it does not establish that these fields have already been submitted.

## Screenshots

13-inch iPad: 2064 × 2752 JPEG with no alpha channel. Each language has five screenshots in this order: Overview, Monitors, Nodes, Settings and About.

English directory: `../images/previews/2064x2752/en-US/`.

Simplified Chinese directory: `../images/previews/2064x2752/zh-Hans/`.

iPhone previews are available under the corresponding size and language directories in `../images/previews/`.

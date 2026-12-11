<div align="center">

# MeetFlow

### Real-Time Video Conferencing Platform

Seamless communication. Smarter meetings. Connected experiences.

![React](https://img.shields.io/badge/React-61DAFB?style=for-the-badge&logo=react&logoColor=black)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Frappe](https://img.shields.io/badge/Frappe-v16-0089FF?style=for-the-badge)
![LiveKit](https://img.shields.io/badge/LiveKit-WebRTC-black?style=for-the-badge)

</div>

---

## Overview

**MeetFlow** is a full-stack video conferencing platform inspired by Google Meet and Zoom. Built with React, Frappe, ERPNext and LiveKit, it provides real-time audio and video communication, meeting scheduling, participant management and automated attendance tracking.

## Live Demo

[![Live Demo](https://img.shields.io/badge/Launch-MeetFlow-000000?style=for-the-badge&logo=googlechrome&logoColor=white)](https://king-interviews-champions-sunset.trycloudflare.com)

> The application is self-hosted. Demo availability depends on the host server, and the public URL may change after a restart.

## Key Features

- Real-time audio, video and screen sharing.
- Instant and scheduled meetings.
- Unique meeting codes and shareable links.
- Waiting room and host-controlled admission.
- Participant removal and meeting termination.
- Meeting history and automated attendance tracking.
- Secure authentication and authorization.
- Responsive desktop and mobile interface.

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | React.js, Vite, Tailwind CSS |
| Backend | Python, Frappe v16, ERPNext v16 |
| Database | MariaDB |
| Background Services | Redis, Frappe Workers |
| Real-Time Communication | LiveKit, WebRTC |
| Deployment | Gunicorn, Nginx, Cloudflare Tunnel |


## Deployment

MeetFlow uses self-hosted application infrastructure with LiveKit Cloud for real-time media and Cloudflare Tunnel for public HTTPS access.

**Start the configured application**

```bash
./scripts/start-meetflow.sh
```

**Stop the application**

```bash
./scripts/stop-meetflow.sh
```

Update the LiveKit webhook endpoint whenever a new public tunnel URL is generated.

## Source Code

| Repository | Description |
|---|---|
| [meetflow-frontend](https://github.com/Virus-0000/meetflow-frontend) | React frontend and meeting interface |
| [meetflow-backend](https://github.com/Virus-0000/meetflow-backend) | Frappe APIs, DocTypes and LiveKit integration |

---

<div align="center">

### Developed by Divyanshu Raj

Full Stack Developer

[![GitHub](https://img.shields.io/badge/GitHub-Virus--0000-181717?style=for-the-badge&logo=github)](https://github.com/Virus-0000)

**MeetFlow — Connecting People Through Technology**

</div>
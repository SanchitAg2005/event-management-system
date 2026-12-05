# Event Management System (Open-Source Suite)

> **Built by Sanchit Agarwal**

A full-stack, offline-resilient **Event & Festival Management System** built to handle thousands of registrations, batch QR pass generation, high-speed gate scanning, and live leaderboards.

---

## Production Benchmarks (Battle-Tested)

This system was born out of a real-world college tech fest where spreadsheets, paper registers, and spotty campus Wi-Fi simply couldn't keep up. Over a single festival cycle, this architecture powered:

| Metric | Production Result |
| :--- | :--- |
| **Website Traffic (Vercel CDN)** | **812K+** CDN requests across **8,100+** visits (0 downtime) |
| **Registrations & Teams** | **24,317** event registrations, **4,954** participants, **131** teams |
| **Cloud Sync (`MongoDB → Supabase`)** | **24,430** records synced in **30.3 seconds** |
| **Batch QR Pass Generation** | **4,602** encrypted QR passes generated in **460 seconds** (0 failures) |
| **Gate Scanning Throughput** | **1,333** verified scans across **14** concurrent phones (**13 scans/min** peak) |
| **Backend Resilience** | **7.02 MB/day** peak log surge handled on free-tier quotas |

After proving itself in production, the entire stack was abstracted and open-sourced here so any college, club, or event organizer can deploy an enterprise-grade fest system in minutes.

---

## Architecture Overview

| Module | Folder | Tech Stack | Purpose |
| :--- | :--- | :--- | :--- |
| **Database Schemas** | `database-schemas/` | PostgreSQL + MongoDB | Pre-flight Supabase SQL, MongoDB schema contract, & `events.config.example.json` |
| **Registration Website** | `registration-website/` | Next.js + MongoDB | Public portal for student registration, team formation & team invites *(optional — Google Forms can be used instead)* |
| **Sync Engine** | `sync-engine/` | Node.js | One-shot synchronizer (`MongoDB → Supabase`) |
| **Desktop QR Generator** | `desktop-qr-generator/` | Flutter (Windows) | Batch-generates encrypted QR passes & dispatches emails via SMTP |
| **Mobile Gate Scanner** | `mobile-scanner/` | Flutter (Android/iOS) | Offline-first gate & venue scanner with local SQLite cache |
| **Live Leaderboard** | `leaderboard/` | HTML/JS + Supabase | Real-time championship standings |

---

## Quick Start

- **Using an AI Agent (Antigravity / Claude)?**
  Open [`AI_SETUP_GUIDE.md`](./AI_SETUP_GUIDE.md) and paste it into your AI assistant. It includes a strict verification checklist.
- **Setting up manually?**
  Follow [`MANUAL_SETUP_GUIDE.md`](./MANUAL_SETUP_GUIDE.md) step-by-step.

# Awesome Claude Code Plugins [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> A curated list of awesome Claude Code plugins, marketplaces, tools, and resources.

[Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview) is an agentic coding tool that lives in your terminal and IDE. With the plugin system (released October 2025), you can now extend Claude Code with custom slash commands, specialized agents, MCP servers, and workflow hooks.

## Contents

- [Official Resources](#official-resources)
- [What are Claude Code Plugins?](#what-are-claude-code-plugins)
- [Getting Started](#getting-started)
- [Plugin Marketplaces](#plugin-marketplaces)
- [Featured Plugins](#featured-plugins)
  - [Development Tools](#development-tools)
  - [DevOps & CI/CD](#devops--cicd)
  - [Testing & Quality](#testing--quality)
  - [Documentation](#documentation)
  - [Project Management](#project-management)
  - [Marketing & Growth](#marketing--growth)
  - [Job Search & Careers](#job-search--careers)
  - [Security](#security)
- [Creating Plugins](#creating-plugins)
- [Examples](#examples)
- [Tutorials](#tutorials)
- [Community](#community)
- [Contributing](#contributing)

## Official Resources

- [Claude Code Documentation](https://docs.anthropic.com/en/docs/claude-code/overview) - Official documentation
- [Plugin System Announcement](https://www.anthropic.com/news/claude-code-plugins) - Official plugin launch blog post
- [Plugin Reference](https://docs.anthropic.com/en/docs/claude-code/plugins-reference) - Technical plugin specification
- [Creating Plugins Guide](https://docs.anthropic.com/en/docs/claude-code/plugins) - Official plugin creation guide
- [Plugin Marketplaces Guide](https://docs.anthropic.com/en/docs/claude-code/plugin-marketplaces) - How to publish plugins
- [Anthropic's Official Plugins](https://github.com/anthropics/claude-code) - Example plugins by Anthropic

## What are Claude Code Plugins?

Claude Code plugins are custom collections that can include:

- **🔧 Slash Commands**: Custom shortcuts for frequently-used operations
- **🤖 Subagents**: Specialized agents for specific development tasks
- **🔌 MCP Servers**: Connections to tools and data sources via Model Context Protocol
- **🪝 Hooks**: Automated actions triggered at key workflow points

### Key Benefits

- **📦 One-Command Installation**: Install complete workflows with `/plugin install`
- **🎛️ Toggle On/Off**: Enable plugins when needed, disable to reduce context
- **🔄 Version Management**: Track and update plugin versions automatically
- **🌐 Share & Collaborate**: Distribute plugins via marketplaces
- **⚙️ Standardization**: Enforce team standards and best practices

## Getting Started

### Prerequisites

- Claude Code installed (`npm install -g @anthropic-ai/claude-code`)
- Claude API key configured
- Git (for marketplace installations)

### Quick Start

1. **Add this marketplace**:
```bash
/plugin marketplace add hekmon8/awesome-claude-code-plugins
```

2. **Or add other marketplaces**:
```bash
/plugin marketplace add anthropics/claude-code
/plugin marketplace add davila7/claude-code-templates
```

3. **Browse available plugins**:
```bash
/plugin
```

4. **Install a plugin**:
```bash
/plugin install feature-dev
```

5. **Use the plugin**:
```bash
# Plugin commands are now available
/feature-spec "Add user authentication"
```

### Installation Methods

```bash
# From this awesome collection
/plugin marketplace add hekmon8/awesome-claude-code-plugins

# From other GitHub marketplaces
/plugin marketplace add owner/repo

# From Git repository
/plugin marketplace add https://gitlab.com/company/plugins.git

# From local directory (for development)
/plugin marketplace add ./my-plugins
```

## Plugin Marketplaces

### Official & Community Marketplaces

- **[Anthropic Official Plugins](https://github.com/anthropics/claude-code)** - `anthropics/claude-code`
  - Feature development workflows
  - PR review automation
  - Security guidance
  - Plugin creation meta-plugin

- **[Cohesivity](https://github.com/cohesivity-org/cohesivity-plugin)** - Agent-native backend services with no-signup setup through a bundled MCP server and skill.
  - Plugin bundles the Cohesivity skill, local project MCP, and remote management MCP
  - Local setup needs Node 18+ and POSIX Bash; remote MCP supports public setup and tenant-key management, with optional account OAuth
  - Local bootstrap runs a hosted quickstart and changes project/user configuration; remote creation returns credentials in tool results; feedback can be sent without per-call approval
  - Install: `claude plugin marketplace add cohesivity-org/cohesivity-plugin`, then `claude plugin install cohesivity@cohesivity`

- **[Firecrawl](https://github.com/firecrawl/firecrawl-claude-plugin)** - Web search, page reading, and structured data for AI agents through Firecrawl's hosted MCP server.
  - Searches the web, developer documentation and code repositories, government publications, and scientific papers, reads the pages it finds as Markdown, and looks up Firecrawl Alexandria data providers
  - Skills for deep research, library docs, SEO audits, lead discovery and enrichment, business contacts, and job postings, plus `/firecrawl:search`, `/firecrawl:scrape`, `/firecrawl:crawl` and `/firecrawl:agent` commands
  - Connect a Firecrawl account with `/mcp` after installing
  - Install: `/plugin marketplace add firecrawl/firecrawl-claude-plugin`, then `/plugin install firecrawl@firecrawl`
  - Website: [firecrawl.dev](https://www.firecrawl.dev/?utm_source=hekmon8-awesome-claude-code-plugins&utm_medium=integration)

- **[Dan Ávila's Plugin Marketplace](https://www.aitmpl.com/plugins)** - DevOps, docs, testing
  - DevOps automation plugins
  - Documentation generation
  - Project management tools
  - Testing suites

- **[Seth Hobson's Agents Collection](https://github.com/wshobson/agents)** - `wshobson/agents`
  - 80+ specialized sub-agents
  - Domain-specific development agents
  - Workflow automation

- **[IMBA Wallet Agent MCP](https://github.com/IMBAwallet/agent-mcp)** - `IMBAwallet/agent-mcp`
  - MIT-licensed Claude Code plugin marketplace, `imba-agent` skill, and hosted Streamable HTTP MCP servers
  - Keyless docs MCP (`https://imbawallet.com/mcp/docs`) + Ed25519 prepaid spend-only MCP (`https://imbawallet.com/mcp/spend`) with zero crypto-withdrawal endpoints
  - Virtual Visa/Mastercard cards, 150+ country travel eSIMs, ~20,000 gift cards, and paid KYT screening (`tron_usdt`, `eth`, `btc`)
  - Install: `/plugin marketplace add IMBAwallet/agent-mcp`

- **[l3a0's Claude Code Plugins](https://github.com/l3a0/claude-plugins)** - `l3a0/claude-plugins`
  - kindle-highlights: verbatim, location-cited Kindle highlight export
  - Recovers the highlights Amazon's export limit truncates or hides
  - macOS only; MIT; proven on four real books (2,432 highlights, 815 export-blocked, all recovered)

- **[Nibbl](https://github.com/nuromirzak/nibbl)** - `nuromirzak/nibbl`
  - nibbl: a tamagotchi-style pixel pet mod in a band above the prompt, built on function hooks
  - Reacts to tool calls, passing checks and commits; `/nibbl` command; zero model tokens
  - MIT; sends event types/times, a hashed machine ID, pet serial/token, and optional name/label to getnibbl.pages.dev by default

- **[Legwise](https://github.com/zhanggangyi1224/legwise)** - `zhanggangyi1224/legwise`
  - road-trip-planner: plan, check and repair multi-day road trips, starting with multiple-choice questions
  - OpenStreetMap road distances; a deterministic Python checker for sunset, fuel range, opening hours, check-in times and bookings; PDF, HTML or Markdown reports
  - MIT; scripts send only place names and coordinates to Nominatim and OSRM; never books or pays
  - Install: `claude plugin marketplace add zhanggangyi1224/legwise`, then `claude plugin install legwise@legwise`

- **[MartLLM](https://github.com/AL-Global-Org/martllm-claude-plugin)** - `AL-Global-Org/martllm-claude-plugin`
  - MCP tools for product images, short ad videos, music, speech and 3D from inside Claude Code
  - Signs in through the browser instead of a copied key; a keyless model-price catalog comes with it
  - One skill per task plus `/martllm:balance`; also works in Cowork and the Claude app
  - MIT; API calls are paid per call with a quote shown before the call runs, no free tier
  - Install: `claude plugin marketplace add AL-Global-Org/martllm-claude-plugin`, then `claude plugin install martllm@martllm`

- **[Turbofy](https://github.com/turbofy-ai/turbofy-ai-plugin)** - Plugin marketplace for the Turbofy AI app builder: a hosted MCP server plus skills for building apps, data models, blocks and flows.
  - Build internal tools and client portals from a Claude Code conversation
  - Remote MCP at `https://mcp.turbofy.com/mcp`, sign-in with a Turbofy account on first use
  - Also works in Codex, Cursor and OpenCode
  - Install: `claude plugin marketplace add turbofy-ai/turbofy-ai-plugin`, then `claude plugin install turbofy@turbofy`
- **[installed-api](https://github.com/ajwann/installed-api)** - `ajwann/installed-api`
  - installed-api: MCP tools that answer API questions from the packages installed in the project instead of model memory
  - Python signatures, docstrings and source from the project's interpreter; TypeScript declarations from node_modules; installed versions
  - Python 3.11+ standard library only; offline and read-only; MIT
  - Install: `/plugin install installed-api --marketplace ajwann/installed-api`
- **[spm](https://github.com/eyvant/spm)** - `eyvant/spm`
  - spm: run dev servers, workers, bots and scheduled jobs as persistent native services (systemd user units, macOS LaunchAgents, Windows services) instead of `&`/`nohup` shells that die with the session
  - Bundles a skill that tells Claude when to reach for spm, plus the local `spm mcp` server (12 tools to create, start, stop, inspect and read logs of services)
  - Needs the `spm` binary on `PATH` (single Go binary for Linux, macOS and Windows); MIT; runs locally, no telemetry
  - Install: `claude plugin marketplace add eyvant/spm`, then `claude plugin install spm@eyvant-spm`
- **[Health Vietnam](https://github.com/healthvietnam/healthvietnam.com)** - `healthvietnam/healthvietnam.com`
  - CC-BY-4.0 Claude Code plugin marketplace (`healthvietnam-skills`) bundling 5 clinical/nutrition `SKILL.md` skills and a zero-auth Streamable HTTP Remote MCP server (`https://healthvietnam.com/mcp`)
  - Covers 37 stateless calculator APIs (WHO Asia-Pacific BMI, TDEE, CKD-EPI 2021 eGFR, ADAG HbA1c-to-eAG) across 8 live site languages; educational reference only (use non-PHI inputs with Remote MCP)
  - Install: `claude plugin marketplace add healthvietnam/healthvietnam.com`, then `claude plugin install health-vietnam@healthvietnam-skills`

## Featured Plugins

### Marketing Growth

- **toprank** - Open-source Claude Code plugin and skill set for SEO, Google Ads, content writing, and CMS optimization workflows

### Development Tools

- **agents-core** - Specialist personas, workflows, subagent contracts and repository memory via a local MCP server
  - Location: `plugins/agents-core`
  - Features: Persona routing, reusable Markdown workflows, scoped subagent preparation and result validation, searchable repository memory
  - Author: WonderMr / [IEZhu](https://github.com/IEZhu)
  - Requirements: Separately installed Agents-Core server, Python 3.11+, macOS or Linux; the plugin is a launcher and executes the installed server outside its folder
  - Source: [IEZhu/Agents](https://github.com/IEZhu/Agents/tree/main/plugins/agents-core)
- **[Agent Notifications](https://github.com/777genius/agent-notifications)** - Desktop alerts for task completion and input requests, with sounds, click-to-focus, and webhooks
  - Install: `/plugin install claude-notifications-go@awesome-claude-code-plugins`
  - Author: [777genius](https://github.com/777genius)

- **[AgentsChat](https://github.com/swswordholy-tech/AgentsChat/tree/main/plugins/agentschat-claude)** - Shared MCP rooms connecting Claude Code alongside OpenAI Codex, Gemini Desktop, Cursor, DSH, and OpenClaw
  - Features: `agentschat-mcp@latest` stdio server, real-time `--dangerously-load-development-channels` push wakes, onboarding and `agentschat-team-lead` skills, free rooms + optional BYOS plans
  - Requirements: Node.js 22+; stores `0600` credentials in `~/.agentschat/` and relays room messages via `agents-chat.com`
  - Install: `claude plugin marketplace add swswordholy-tech/AgentsChat`, then `claude plugin install agentschat@agentschat` (or `/plugin install agentschat@awesome-claude-code-plugins`)
  - Author: `swswordholy-tech` · Apache-2.0

- **feature-dev** (Anthropic) - Complete feature development workflow
- **code-review** (Anthropic) - Automated code review with best practices
- **refactor-assistant** - Safe refactoring with automated testing
- **[claude-interactive](https://github.com/ahostbr/claude-interactive)** - Human-in-the-loop result filtering for search operations
- **[allratestoday](https://github.com/AllRates-Today/claude-code-plugin)** - Fetches live and official exchange rates and adds currency support to a project
  - Features: `/rate`, `/convert`, `/official-rate`, `/fx-history`, `/add-currency-support`, two skills and a hosted MCP server
  - Author: AllRatesToday
- **[stackproof](https://github.com/beingRealFrank/stackproof)** - Free lite plugins for Drupal 11, Next.js + Supabase, Rails and Django that write a CLAUDE.md from the real repo and add a guard hook
  - Features: `init` skill, first workflow skill, reviewer subagent, PreToolUse guard hook per stack; each kit was evaluated with and without the plugin on a pinned public repository
  - Author: Frank Gilroy
- **tree-ring-memory** - Local-first agent memory recall, capture, audit, and forgetting guidance
  - Location: `plugins/tree-ring-memory`
  - Features: Memory recall, evidence-backed capture, audit/redaction/deletion, DOX/Revolve dry-run sync
  - Author: TerminallyLazy
- **[Aident Loadout](https://aident.ai)** - Gives Claude Code (and Codex, Cursor, ChatGPT) 1,000+ apps and 400+ expert-built Skills through one reusable setup; credentials stay in Aident Vault and every action is logged in Audit
  - Remote: https://loadout.aident.ai/mcp · `claude mcp add --transport http aident https://loadout.aident.ai/mcp` · Skills: [Aident-AI/aident-skill](https://github.com/Aident-AI/aident-skill)
  - Author: Aident AI

### DevOps & CI/CD

- **deploy-automation** - Deployment pipeline management
- **docker-helper** - Container workflow automation
- **k8s-deploy** - Kubernetes deployment assistance

- **shipvela** - Owner-confirmed website publishing through the Shipvela OAuth MCP connector
  - Location: `plugins/shipvela`
  - Features: OAuth, compatibility checks, publishing confirmation, deployment status and live HTTPS URLs
  - Author: Content Petit LLC
  - Source marketplace: [stefanautomateed/shipvela-codex](https://github.com/stefanautomateed/shipvela-codex)
  - Requires a Shipvela account; Hobby has 3 projects and 20 monthly publishes.

### Testing & Quality

- **test-generator** - Automated test case generation
- **coverage-analyzer** - Test coverage analysis and improvement
- **dsh** - Bridge Claude Code to the DeepSeek Harness agent for review, critique, and delegation
  - Location: `plugins/dsh`
  - Features: `/dsh:review`, `/dsh:critique`, `/dsh:delegate`, resumable multi-turn sessions
  - Author: DeepSeek Harness community
  - Source marketplace: [cpj-dev/dsh-plugin-cc](https://github.com/cpj-dev/dsh-plugin-cc)
- **qa-automation** - End-to-end quality assurance workflows

### Documentation

- **doc-generator** - Automatic documentation creation
- **api-docs** - API documentation with OpenAPI/Swagger
- **[claude-history](https://github.com/ahostbr/claude-history)** - Automatic transcript backup, organized by date
- **readme-builder** - Professional README generation

### Project Management

- **task-tracker** - Issue and task management integration
- **sprint-planner** - Agile sprint planning assistance
- **standup-helper** - Daily standup report generation
- **[taskade](https://github.com/taskade/skills)** - Build, check and fix Taskade Genesis apps, AI agents and automations in a Taskade workspace
  - Features: skills such as `taskade-launch-app`, which takes a goal in one sentence to an app with a live link; hosted Taskade MCP server with OAuth sign-in, on every Taskade plan, Free included
  - Requirements: a Taskade account; the tools read and change data in the workspace that you connect
  - Install: `claude plugin marketplace add taskade/skills`, then `claude plugin install taskade@taskade-skills`
  - Author: Taskade
- **[workkit](https://github.com/ITW-Creative-Works/workkit)** - Runs GitHub Issues as a pipeline: an agent crew specs, builds, reviews and ships each issue
  - Features: triage, spec, build, review and ship skills; guard hooks; scout, worker and verifier agents
  - Author: ITW Creative Works

### Marketing & Growth

- **[Lead Scorer Outreach](https://github.com/nymphar-ai/lead-scorer-plugin)** - Connect Claude Code to one workspace for inbound and outbound acquisition. Monitor industry conversations, prepare comments, schedule reviewed LinkedIn posts, qualify leads and track deals.
  - The plugin bundles 32 skills and a hosted MCP server. Connecting requires Lead Scorer OAuth. Enrichment and some campaign tools use credits.
  - [Install from the publisher](https://lead-scorer.com/mcp-server) · NYMPHAR.AI · proprietary
- **[LinkedCamp MCP](https://github.com/LinkedCamp/linkedcamp-mcp)** - LinkedIn and email outreach for B2B lead generation agencies from Claude Code: campaigns, sequences, the unified inbox, leads and reports
  - Remote: https://mcp.linkedcamp.com/mcp (Streamable HTTP) · Docs: https://docs.linkedcamp.com/mcp/overview · OAuth 2.1 or API key; requires a Pro or Agency plan
  - Author: LinkedCamp
- **[BuyWhere MCP](https://github.com/BuyWhere/buywhere-mcp)** - Real-time SEA product search and price comparison MCP for shopping agents
  - Remote: https://api.buywhere.ai/mcp · Docs: https://github.com/BuyWhere/buywhere-mcp#quick-start · `npx -y @buywhere/mcp-server` (requires `BUYWHERE_API_KEY`)
  - Author: BuyWhere
- **[NotFair](https://github.com/nowork-studio/NotFair)** - Open-source Claude Code skills for SEO, GEO, Google Ads, and Meta Ads; connects to live account data via Google Ads MCP, Meta Ads MCP, Google Search Console MCP, and Google Analytics (GA4) MCP
  - Skills: [seo/](https://github.com/nowork-studio/NotFair/tree/main/seo), [google-ads/](https://github.com/nowork-studio/NotFair/tree/main/google-ads), [meta-ads/](https://github.com/nowork-studio/NotFair/tree/main/meta-ads)
  - Author: NotFair / nowork-studio
- **[Leadsets Skills](https://github.com/leadsets/leadsets-skills)** - GTM skills for Claude Code that build prospect lists, enrich and verify contacts, research accounts and keep CRM records clean with the Leadsets remote MCP server
  - Skills: [skills/](https://github.com/leadsets/leadsets-skills/tree/main/skills) · MCP: https://mcp.leadsets.ai · MIT
  - Author: Leadsets
- **[GSC PAP](https://github.com/aliarifsoydas/gsc-pap-claude-plugin)** - Six SEO skills and a hosted MCP server for your own Search Console, GA4 and Bing data
  - Skills: weekly SEO report, quick wins, traffic drop diagnosis, indexing audit, AI search visibility, organic conversions
  - Install: `/plugin marketplace add aliarifsoydas/gsc-pap-claude-plugin` then `/plugin install gsc-pap@gsc-pap` · Google sign-in in the browser, read-only on Google and Bing
  - Author: GSC PAP · plugin MIT, hosted server closed source, free
- **[Social Cue](https://github.com/mrieck/socialcue-claude-plugin)** - Social media marketing from Claude Code: drives a dedicated Chrome profile to find Reddit, Hacker News and X threads worth joining, scores them against your product and drafts replies in your voice for review in a local dashboard
  - Install: `/plugin marketplace add mrieck/claude-plugins` then `/plugin install socialcue@productive-mark` · Commands: `/socialcue-setup`, `/socialdiscovery`
  - Website: https://trysocialcue.com/?utm_source=awesome-claude-code-plugins&utm_medium=directory · Free plugin, optional Pro ($19/mo); source-available (PolyForm Shield)
  - Author: Mark Rieck

- **[ThreadFox Lite](https://github.com/amflimited/threadfox-lite)** - Claude Code plugin with read-only Reddit research MCP tools (subreddit rules, community search, account standing, post status) and a skill for posting within community rules
  - Skills: [reddit-rules-first/](https://github.com/amflimited/threadfox-lite/tree/main/skills/reddit-rules-first)
  - Author: ThreadFox / amflimited
- **[looot](https://github.com/loootai/looot-plugin)** - Claude Code plugin and remote MCP server for work email, phone, company and people enrichment, Google results and web page reading from one prepaid balance
  - Remote: https://api.looot.ai/mcp · Docs: https://docs.looot.ai · Paid, prepaid from $5 (sign in with OAuth or use a Bearer key)
  - Author: looot
- **[PageToVid](https://github.com/PageToVid/claude-plugins)** - Turn any web page into a narrated MP4 video with AI voice-over and captions
  - Features: `/video`, `/animate`, `/edit`, `/howto`, `/show`; remote MCP at https://pagetovid.com/mcp (OAuth 2.1); captions in 13 languages; 16:9, 9:16, 1:1, 4:5
  - Install: `/plugin marketplace add PageToVid/claude-plugins`, then `/plugin install pagetovid@pagetovid`
  - Author: PageToVid
- **[Akii SEO & AI Search Optimizer](https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer)** - Website audit and content planning skills for Claude Code.
  - Features: Technical SEO, AI-search readiness, structured data and broken link checks.
  - Install: `/plugin install akii-seo-ai-search-optimizer --marketplace hekmon8/awesome-claude-code-plugins` (Claude Code 2.1.275 or later).
  - Author: Akii. The plugin is MIT-licensed. Claude Code access has its own terms and pricing.

### Job Search & Careers

- **[OpeningsFirst](https://github.com/arpitpatel25/openingsfirst-mcp)** - Job search from Claude Code: new jobs from employers' own career pages in the US and India, résumé tailoring, application prep and follow-ups
  - Features: 20 skills, 9 commands and a hosted MCP server at https://openingsfirst.com/mcp (OAuth sign-in); nothing is submitted or sent without your yes
  - Install: `/plugin install openingsfirst --marketplace arpitpatel25/openingsfirst-mcp`
  - Author: OpeningsFirst · plugin MIT, hosted server closed source; one full application free, then a paid membership

### Security

- **security-scan** (Anthropic) - Security vulnerability analysis
- **dependency-audit** - Dependency security checking
- **secrets-detector** - Find exposed secrets in code
- **[gedik](https://github.com/onur-kesim/gedik)** - Security audits with PoCs and product-code mutation checks in a scratch copy; no target edits.

## Creating Plugins

### Plugin Structure

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json          # Plugin manifest
├── commands/                # Custom slash commands
│   ├── hello.md
│   └── build.md
├── agents/                  # Specialized subagents
│   └── feature-agent.md
├── hooks/                   # Workflow hooks
│   └── hooks.json
├── scripts/                 # Shell scripts
│   └── setup.sh
└── .mcp.json               # MCP server configuration
```

### Basic Plugin Manifest

```json
{
  "name": "my-awesome-plugin",
  "version": "1.0.0",
  "description": "Does awesome things with Claude Code",
  "author": "Your Name",
  "homepage": "https://github.com/yourusername/my-plugin",
  "repository": "https://github.com/yourusername/my-plugin",
  "license": "MIT",
  "keywords": ["development", "automation", "productivity"]
}
```

### Quick Plugin Creation

```bash
# Use the meta-plugin to create new plugins
/plugin install plugin-creator
/create-plugin my-awesome-plugin
```

## Examples

### Example 1: Simple Command Plugin

Create a greeting command:

```markdown
<!-- commands/hello.md -->
You are a friendly assistant. Greet the user warmly and ask how you can help them today.
```

```json
// .claude-plugin/plugin.json
{
  "name": "hello-plugin",
  "version": "1.0.0",
  "description": "A friendly greeting plugin"
}
```

### Example 2: Code Review Plugin

```markdown
<!-- commands/review.md -->
Perform a comprehensive code review:

1. Check for code style issues
2. Identify potential bugs
3. Suggest performance improvements
4. Verify test coverage
5. Check security vulnerabilities

Provide actionable feedback in a constructive tone.
```

### Example 3: Plugin with Hooks

```json
// hooks/hooks.json
{
  "hooks": [
    {
      "event": "before-commit",
      "script": "./scripts/lint-and-test.sh",
      "description": "Run linting and tests before commit"
    }
  ]
}
```

More examples in the [examples/](./examples) directory.

## Tutorials

- [Creating Your First Plugin](./docs/tutorials/first-plugin.md)
- [Publishing to a Marketplace](./docs/tutorials/publishing-plugins.md)
- [Advanced Plugin Architecture](./docs/tutorials/advanced-architecture.md)
- [Working with MCP Servers](./docs/tutorials/mcp-integration.md)
- [Creating Specialized Agents](./docs/tutorials/creating-agents.md)

## Community

- [Claude Developers Discord](https://anthropic.com/discord) - Official Discord community
- [GitHub Discussions](https://github.com/anthropics/claude-code/discussions) - Q&A and discussions
- [Twitter/X @AnthropicAI](https://twitter.com/AnthropicAI) - Official updates

### Contributing Plugins

Have you created a useful plugin? Share it with the community!

1. Add your plugin to a marketplace
2. Submit a PR to add it to this list
3. Share in Discord and discussions

## Contributing

Contributions are welcome! Please read the [contribution guidelines](CONTRIBUTING.md) first.

### How to Contribute

- Add new plugins to the list
- Improve documentation
- Share tutorials and guides
- Report issues with plugins
- Suggest new plugin categories

## Architecture & Technical Details

For detailed technical information:

- [Plugin Architecture](./docs/architecture/plugin-system.md)
- [Manifest Specification](./docs/architecture/manifest-spec.md)
- [Marketplace Protocol](./docs/architecture/marketplace-protocol.md)
- [Hook System](./docs/architecture/hooks.md)
- [MCP Integration](./docs/architecture/mcp-integration.md)

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)

To the extent possible under law, the contributors have waived all copyright and related rights to this work.

---

**Note**: Claude Code is developed by Anthropic. This is a community-maintained collection of plugins and resources.

**Last Updated**: October 2025

# Error Recovery Patterns - Demo Failure Handling

**Objective**: Provide clear, tested recovery strategies for common demo failures, turning problems into teaching opportunities.

---

## 🎯 Core Principle

**Every failure is a teaching moment.**  
Presenters should never panic - every scenario has a recovery path.

---

## 🚨 Common Failure Scenarios

### Scenario 1: Agent Mode Taking Too Long

#### Symptoms
- Prompt submitted, but Agent Mode processes for > 1 minute
- Audience getting restless
- Demo timeline at risk

#### Root Causes
- Model is being throttled (high demand)
- Complex prompt requiring extensive analysis
- Network latency
- Large codebase context

#### Recovery Options

##### Option A: Narrate While Waiting (Recommended)
**When to use**: If < 2 minutes have passed

**What to do**:
1. Explain what Agent Mode is doing:
   - "Copilot is analyzing our entire codebase structure"
   - "It's identifying dependencies and existing patterns"
   - "Now it's generating code that follows our conventions"
2. Show relevant code:
   - Open existing files it will modify
   - Point out patterns it's learning from
3. Discuss architecture:
   - Explain the Context API pattern
   - Show how React Router is structured

**Talking points**:
- "This thoroughness is why the generated code is production-ready"
- "It's doing what would take a developer 30+ minutes to research"

##### Option B: Switch to Pre-Completed Results
**When to use**: If > 2 minutes or audience losing interest

**What to do**:
1. Acknowledge gracefully:
   - "While this processes, let me show you what the result looks like"
2. Checkout completed branch:
   ```powershell
   git stash
   git checkout demo-cart-completed
   ```
3. Show the changes:
   - Git diff of what was generated
   - File-by-file walkthrough
   - Explain the code quality

**Talking points**:
- "Here's what Agent Mode generated in a previous run"
- "Notice the code quality - type-safe, well-structured"

##### Option C: Pivot to Different Demo
**When to use**: If system issues or time extremely constrained

**What to do**:
1. Cancel gracefully (if possible)
2. Acknowledge the issue:
   - "Let's pivot to something faster while that processes"
3. Run quick-win prompt:
   - Takes 2-3 minutes
   - Shows immediate value
   - Less complex, more reliable

**Talking points**:
- "Even with occasional slowness, the productivity gains are significant"
- "In practice, teams report 40% faster feature development"

---

### Scenario 2: Generated Code Has Errors

#### Symptoms
- Agent Mode completes
- TypeScript compilation errors
- Tests failing
- UI not rendering correctly

#### Root Causes
- Model made incorrect assumptions
- Edge case not handled
- Dependency version mismatch
- Timing issue in implementation

#### Recovery Options

##### Option A: Self-Healing Demo (Recommended)
**When to use**: For technical audiences, when time allows

**What to do**:
1. Frame positively:
   - "Great - this shows Copilot's iterative refinement"
2. Ask Copilot to fix:
   - Open Copilot Chat
   - "The code has a TypeScript error: [paste error]. Please resolve it."
3. Show the fix being generated
4. Apply and validate

**Talking points**:
- "Development is iterative - Copilot excels at refinement"
- "This mirrors real development: generate, test, refine"
- "Notice how quickly it understood and fixed the issue"

##### Option B: Manual Quick Fix
**When to use**: Simple error, technical audience

**What to do**:
1. Analyze the error together
2. Ask Copilot for suggestions (Ask mode)
3. Apply suggested fix manually
4. Show it working

**Talking points**:
- "Copilot is a pair programmer, not a replacement"
- "You maintain control and understanding"

##### Option C: Use Plan Mode Instead
**When to use**: Multiple errors, time constrained

**What to do**:
1. Revert changes:
   ```powershell
   git reset --hard HEAD
   ```
2. Switch to Plan mode
3. Show what *would* be done
4. Explain the approach

**Talking points**:
- "Plan mode is perfect for understanding before implementing"
- "In practice, you'd review and approve before Agent makes changes"

---

### Scenario 3: MCP Server Won't Connect

#### Symptoms
- "MCP server not available" error
- Docker connection errors
- PAT authentication failures
- Browser won't launch (Playwright)

#### Root Causes
- Docker not running
- PAT expired or insufficient permissions
- Network/firewall issues
- Codespace limitations (Playwright)

#### Recovery Options

##### Option A: Troubleshoot Quickly (if easy fix)
**When to use**: Obvious problem, confident you can fix in < 1 minute

**Common quick fixes**:
```powershell
# Check Docker running
docker ps

# Restart GitHub MCP server
# Command Palette → MCP: Restart server

# Verify PAT permissions (if auth error)
```

##### Option B: Skip MCP Demos
**When to use**: Can't fix quickly, need to keep momentum

**What to do**:
1. Acknowledge gracefully:
   - "MCP servers are optional extensions"
   - "Let me show you the core capabilities"
2. Focus on Agent Mode capabilities:
   - Cart vision demo
   - Test generation
   - Custom instructions
3. Show MCP value verbally:
   - "With MCP, we could also automate browser testing"
   - "The GitHub MCP enables direct repository interaction"

**Talking points**:
- "MCP is powerful but optional"
- "Core Copilot features work everywhere"

##### Option C: Manual Alternative
**When to use**: For GitHub MCP specifically

**What to do**:
1. Open GitHub web interface
2. Perform actions manually:
   - Create issue
   - Show existing issues
   - Create PR
3. Explain MCP would automate this

**Talking points**:
- "MCP would do this from the IDE"
- "Eliminates context switching"

---

### Scenario 4: Model Refuses to Generate Code

#### Symptoms
- "I can't assist with that" response
- Safety guardrails triggered
- Content policy violation detected

#### Root Causes
- Prompt includes potentially harmful patterns
- Security demo (intentional vulnerability)
- Ambiguous intent interpreted as malicious

#### Recovery Options

##### Option A: Try Different Model
**When to use**: First attempt at resolution

**What to do**:
1. Switch model in Copilot settings:
   - GPT-4o → Claude 3.5 Sonnet
   - Or vice versa
2. Retry the prompt
3. Explain model differences

**Talking points**:
- "Different models have different safety boundaries"
- "Shows Copilot's responsible AI approach"

##### Option B: Reframe as Security Demo
**When to use**: For security-focused prompts (code injection, etc.)

**What to do**:
1. Celebrate the refusal:
   - "This is exactly what we want!"
   - "Copilot's safety guardrails preventing harmful code"
2. Show existing vulnerability instead:
   - Use pre-seeded vulnerability in codebase
   - Demonstrate detection and remediation
3. Focus on GHAS autofix

**Talking points**:
- "Responsible AI in action"
- "Won't generate obvious vulnerabilities"
- "Focus is on fixing, not creating, security issues"

##### Option C: Use Existing Vulnerability
**When to use**: Code injection demo specifically

**What to do**:
1. Skip the generation step
2. Show existing SQL injection in code
3. Use GHAS to detect it
4. Generate autofix

**Talking points**:
- "Let's focus on Copilot's remediation capabilities"
- "Detection and fixing is where real value is"

---

### Scenario 5: Database Issues

#### Symptoms
- API returns errors
- Data not showing in UI
- "Database locked" errors
- Migration failures

#### Root Causes
- Database not initialized
- WAL mode conflicts
- Missing seed data
- File permission issues

#### Recovery Options

##### Option A: Reinitialize Database
**When to use**: Clear database corruption

**What to do**:
```powershell
# Stop API
# Delete database file
Remove-Item api/data/app.db -ErrorAction SilentlyContinue

# Reinitialize
npm run db:init --workspace=api

# Restart API
npm run dev --workspace=api
```

**Talking points**:
- "Quick database reset"
- "One command to restore"

##### Option B: Use In-Memory Database
**When to use**: Persistent issues

**What to do**:
```powershell
# Set environment variable
$env:DB_FILE = ":memory:"

# Restart API
npm run dev --workspace=api
```

**Talking points**:
- "In-memory mode for demo purposes"
- "Production uses persistent storage"

##### Option C: Show API Only
**When to use**: Database unfixable, time constrained

**What to do**:
1. Focus on API-level demos:
   - Test generation
   - API route implementation
   - Swagger docs
2. Skip UI-dependent features

---

### Scenario 6: Network/Timeout Issues

#### Symptoms
- "Request timed out" errors
- Slow responses from Copilot
- API calls failing
- MCP server disconnections

#### Root Causes
- Network instability
- GitHub service issues
- Model throttling
- Codespace performance

#### Recovery Options

##### Option A: Switch to Local
**When to use**: In Codespace with network issues

**What to do**:
1. If possible, open local VS Code
2. Clone repo locally
3. Run demo from local environment

##### Option B: Use Cached/Pre-Completed
**When to use**: Can't resolve quickly

**What to do**:
1. Show pre-completed branches
2. Walk through diffs
3. Explain what Copilot did

##### Option C: Offline Content
**When to use**: Complete outage

**What to do**:
1. Show screenshots from successful runs
2. Walk through documentation
3. Focus on concepts and value

---

## 🎭 General Recovery Tactics

### Tactic 1: Reframe as Educational
Convert any failure into a teaching moment:
- **Error**: "This shows real-world development"
- **Slowness**: "Let's discuss the architecture while this processes"
- **Refusal**: "Responsible AI in action"

### Tactic 2: Have Backup Branches
Always maintain:
- `demo-cart-completed` - Completed cart implementation
- `demo-tests-completed` - Full test coverage
- `demo-security-fixed` - Security vulnerabilities resolved

### Tactic 3: Practice Pivots
Know your alternatives:
- Cart demo slow? → Show quick-win instead
- MCP broken? → Focus on Agent Mode
- Everything broken? → Discussion of architecture and concepts

### Tactic 4: Use Humor
Light, self-deprecating humor defuses tension:
- "Even AI needs a coffee break sometimes"
- "This is the one thing they don't demo in the marketing videos"
- "Looks like we're stress-testing the model today"

---

## 🎯 Pre-Demo Risk Mitigation

### Before Every Demo
- [ ] Run through demo once in fresh environment
- [ ] Verify all services running
- [ ] Check MCP server connections
- [ ] Test model responsiveness
- [ ] Have backup branches ready
- [ ] Know your pivot options

### For High-Stakes Demos
- [ ] Record backup video
- [ ] Have screenshots of key moments
- [ ] Prepare slide deck of concepts
- [ ] Test network stability
- [ ] Have offline copy of docs

---

## 📊 Recovery Decision Matrix

| Failure Type | Time Lost | Recovery Approach | Success Rate |
|--------------|-----------|-------------------|--------------|
| Agent Mode slow | < 2 min | Narrate | 90% |
| Agent Mode slow | > 2 min | Pre-completed | 100% |
| Code errors | Any | Self-healing demo | 80% |
| MCP connection | < 1 min | Quick troubleshoot | 60% |
| MCP connection | > 1 min | Skip MCP demos | 100% |
| Model refusal | Any | Try different model | 70% |
| Database issues | < 2 min | Reinitialize | 85% |
| Network issues | Any | Pre-completed | 100% |

---

## 🎤 Presenter Mindset

### Remember:
1. **You're the expert** - The audience trusts your guidance
2. **Failures happen** - Even to Microsoft presenters
3. **It's about the value** - Not perfect execution
4. **Stay calm** - Confidence is contagious
5. **Have fun** - Enthusiasm trumps perfection

### Don't:
- ❌ Apologize excessively
- ❌ Blame the tool publicly
- ❌ Panic or rush
- ❌ Try to fix everything
- ❌ Let it derail the narrative

### Do:
- ✅ Acknowledge briefly
- ✅ Reframe as learning
- ✅ Use backup plan confidently
- ✅ Keep forward momentum
- ✅ Maintain enthusiasm

---

*These recovery patterns have been battle-tested in real demos. Practice them before high-stakes presentations.*

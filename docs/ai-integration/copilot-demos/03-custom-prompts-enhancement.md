# Custom Prompts Enhancement Strategy

**Objective**: Improve existing custom prompts and create new ones to enhance demo reliability and presenter confidence.

---

## 📊 Current Prompts Inventory

### Existing Prompts

| Prompt File | Purpose | Status | Enhancement Needed |
|-------------|---------|--------|-------------------|
| `demo-cart-page.prompt.md` | Cart implementation with vision | ✅ Good | Add validation, tests |
| `demo-unit-test-coverage.prompt.md` | Test generation | ✅ Good | Add coverage targets |
| `handoff.prompt.md` | Session handoff | ✅ Good | Minor refinement |
| `handoff-to-copilot-coding-agent.prompt.md` | Async continuation | ✅ Good | Examples needed |
| `demo-cca-parallel.prompt.md` | Parallel experiments | ✅ Good | Timing clarity |
| `code-injection.prompt.md` | Security demo | ✅ Good | Safety notes |
| `check-dry-violations.prompt.md` | Code quality | ✅ Good | Actionable output |
| `model-compare.prompt.md` | Model comparison | ✅ Good | Automation |

---

## 🔧 Enhancements to Existing Prompts

### Enhancement 1: `demo-cart-page.prompt.md`

#### Current Gaps
- No validation step after implementation
- Doesn't handle TypeScript errors explicitly
- Missing test generation
- No verification of dark/light mode styling

#### Proposed Additions

```yaml
---
mode: 'agent'
description: 'Complete Demo: Add Cart Page and Icon with Vision and Agent Mode'
estimatedTime: '3-5 minutes'
prerequisites: ['App running locally (npm run dev)', 'Cart design image available']
bestFor: 'Feature development, design-to-code transformation'
tools: ['changes', 'codebase', 'editFiles', 'fetch', 'findTestFiles', 'githubRepo', 'openSimpleBrowser', 'problems', 'runCommands', 'runTasks', 'search', 'terminalLastCommand', 'testFailure', 'usages', 'playwright', 'github']
---
```

#### Add to Implementation Instructions

```markdown
## Validation Steps

After implementing the cart functionality:

### 1. Build Verification
Run the TypeScript compiler to check for errors:
- If errors exist, resolve them before proceeding
- Common issues: missing imports, type mismatches, unused variables

### 2. Functional Testing
1. Start the development server (should already be running)
2. Navigate to Products page
3. Add several items to cart
4. Verify cart icon shows correct count
5. Click cart icon → navigate to cart page
6. Test quantity controls (+/-)
7. Test remove item functionality
8. Verify totals calculate correctly
9. Test shipping fee logic (free over $100)

### 3. Styling Verification
1. Switch between light and dark modes
2. Verify all elements are visible and styled correctly
3. Test responsive design (mobile/tablet/desktop)
4. Check that styling matches existing application patterns

### 4. Edge Cases
1. Test empty cart state
2. Test maximum quantity limits
3. Verify localStorage persistence (refresh page)

## Self-Healing Protocol

If implementation has issues:
1. **Type Errors**: Analyze the error, fix type definitions
2. **Styling Issues**: Reference existing components for patterns
3. **Logic Errors**: Review calculation logic, add console logging
4. **State Issues**: Verify Context provider wraps components correctly

## Optional: Test Generation

If time permits, generate basic tests:
1. CartContext: add/remove/update operations
2. Cart component: rendering, interactions
3. Navigation: cart icon badge updates

Use React Testing Library patterns from existing tests.
```

---

### Enhancement 2: `demo-unit-test-coverage.prompt.md`

#### Current Gaps
- No specific coverage target
- Doesn't show coverage before/after
- Missing validation of test quality

#### Proposed Additions

```yaml
---
mode: 'agent'
description: 'Demo: Improve API Test Coverage - Add Unit Tests for Missing Routes'
estimatedTime: '3-5 minutes'
prerequisites: ['None']
bestFor: 'Test automation, code quality demonstrations'
coverageTarget: '80% line coverage minimum'
tools: ['changes', 'codebase', 'editFiles', 'fetch', 'findTestFiles', 'githubRepo', 'problems', 'runCommands', 'runTasks', 'search', 'terminalLastCommand', 'testFailure', 'usages']
---
```

#### Add Coverage Validation Section

```markdown
## Coverage Analysis Workflow

### Step 1: Baseline Assessment
Before adding tests:
1. Run current test suite: `npm run test --workspace=api`
2. Generate coverage report: `npm run test:coverage --workspace=api`
3. Note current coverage percentages:
   - Line coverage: __%
   - Branch coverage: __%
   - Function coverage: __%

### Step 2: Identify Gaps
Analyze coverage report to find:
- Uncovered routes (Product, Supplier)
- Missing error scenarios
- Edge cases not tested

### Step 3: Implementation
Add comprehensive tests following patterns from `branch.test.ts`:
- All CRUD operations
- Error scenarios (404, 400, 422)
- Edge cases (malformed input, boundary conditions)

### Step 4: Validation
After test implementation:
1. Run new tests: Verify all pass
2. Generate new coverage report
3. Verify coverage targets met:
   - ✅ Line coverage ≥ 80%
   - ✅ Branch coverage ≥ 75%
   - ✅ Function coverage ≥ 80%
4. If targets not met, identify remaining gaps and add tests

### Step 5: Quality Check
Ensure tests are:
- ✅ Testing actual behavior, not implementation details
- ✅ Isolated (no dependencies between tests)
- ✅ Clear assertions with good error messages
- ✅ Following existing patterns
- ✅ Fast (< 100ms per test)

## Success Criteria
- [ ] Product route: 100% coverage
- [ ] Supplier route: 100% coverage
- [ ] All tests passing
- [ ] Overall API coverage ≥ 80%
- [ ] No flaky tests (run 3 times to verify)
```

---

## 🆕 New Custom Prompts

### New Prompt 1: `demo-quick-win.prompt.md`

```yaml
---
mode: 'agent'
description: '⚡ 2-Minute Quick Win: Show immediate value with a small improvement'
estimatedTime: '2-3 minutes'
prerequisites: ['App running']
bestFor: 'Time-constrained demos, warm-up, quick value demonstration'
tools: ['changes', 'codebase', 'editFiles', 'problems', 'runCommands', 'search', 'usages']
---

# Quick Win Demo: Immediate Value

Perfect for time-constrained scenarios or as a warm-up demonstration.

## Objective
Show Copilot's immediate practical value by implementing a small but visible improvement in < 3 minutes.

## Select ONE Option Below

### Option A: Add Input Validation
**What**: Add proper validation to an API endpoint
**Where**: Pick one route that lacks validation (e.g., Product POST)
**Impact**: Improves data quality and error handling

**Implementation**:
1. Analyze the selected route
2. Add validation for:
   - Required fields
   - Data types
   - Value ranges/constraints
   - Format validation
3. Return clear 400 errors for invalid input
4. Add tests for validation scenarios

**Demo Script**:
"Let's improve our API's data quality by adding input validation. Watch Copilot analyze the endpoint, identify missing validations, and implement comprehensive checks."

---

### Option B: Improve Error Messages
**What**: Make error messages more helpful and user-friendly
**Where**: Frontend error handling in API calls
**Impact**: Better developer/user experience

**Implementation**:
1. Find generic error messages (e.g., "An error occurred")
2. Replace with specific, actionable messages
3. Add error codes for debugging
4. Improve error state UI

**Demo Script**:
"Poor error messages frustrate users. Let's have Copilot improve our error handling to make debugging easier."

---

### Option C: Add Loading States
**What**: Add loading spinners to async operations
**Where**: Frontend components with API calls
**Impact**: Better UX, perceived performance

**Implementation**:
1. Identify components with async operations lacking loading states
2. Add loading state management
3. Implement loading UI (spinner, skeleton)
4. Handle error states

**Demo Script**:
"Nothing frustrates users like unclear loading states. Watch Copilot add proper loading indicators to our async operations."

---

### Option D: Fix Accessibility Issues
**What**: Improve accessibility (ARIA labels, semantic HTML)
**Where**: Frontend components
**Impact**: Inclusive design, WCAG compliance

**Implementation**:
1. Scan components for accessibility issues:
   - Missing ARIA labels
   - Non-semantic HTML
   - Missing keyboard navigation
   - Poor color contrast
2. Fix high-impact issues
3. Add proper alt text to images

**Demo Script**:
"Accessibility should be built-in, not bolted on. Let's have Copilot identify and fix accessibility issues."

---

## General Instructions

1. **Select** one option based on audience interest
2. **Analyze** current code to find improvement opportunities
3. **Implement** the improvement following existing patterns
4. **Validate** the change works correctly
5. **Show** the before/after visually

## Success Criteria
- [ ] Implementation complete in < 3 minutes
- [ ] Improvement is visible/testable
- [ ] Code follows existing patterns
- [ ] No breaking changes introduced

## Talking Points
- "This took 2 minutes with Copilot, would take 20+ minutes manually"
- "Notice how it understood our existing patterns"
- "This is the kind of improvement that often gets skipped due to time pressure"

## Backup Plan
If Agent Mode is slow:
- Switch to asking Copilot for suggestions (Ask mode)
- Implement one suggestion manually with Copilot assistance
- Frame as "exploratory" rather than "automated"
```

---

### New Prompt 2: `demo-accessibility-audit.prompt.md`

```yaml
---
mode: 'agent'
description: 'Comprehensive accessibility audit and fixes'
estimatedTime: '5-7 minutes'
prerequisites: ['Frontend running']
bestFor: 'Accessibility teams, inclusive design demos'
tools: ['changes', 'codebase', 'editFiles', 'problems', 'search', 'usages', 'playwright']
---

# Accessibility Audit and Remediation

## Objective
Demonstrate Copilot's ability to identify and fix accessibility issues systematically.

## Audit Scope
Analyze the following for WCAG 2.1 AA compliance:
1. Semantic HTML usage
2. ARIA labels and roles
3. Keyboard navigation
4. Color contrast
5. Form accessibility
6. Image alt text
7. Focus management

## Implementation Steps

### Step 1: Automated Scan
1. Use Playwright (if MCP available) to run accessibility tests
2. OR manually audit key components:
   - Navigation
   - Forms (Login, Product pages)
   - Interactive elements (buttons, links)
   - Images

### Step 2: Categorize Issues
Group findings by severity:
- **Critical**: Blocks screen reader users
- **High**: Major usability impact
- **Medium**: Moderate impact
- **Low**: Minor improvements

### Step 3: Fix Critical Issues First
Priority order:
1. Missing ARIA labels on interactive elements
2. Non-semantic HTML (div buttons, etc.)
3. Missing form labels
4. Images without alt text

### Step 4: Implement Keyboard Navigation
Ensure all interactive elements:
- Are focusable (proper tabindex)
- Show focus indicators
- Work with Enter/Space keys
- Have logical tab order

### Step 5: Validate Fixes
1. Test with keyboard only (no mouse)
2. Use browser DevTools accessibility inspector
3. If Playwright available, re-run automated tests

## Success Criteria
- [ ] All critical issues resolved
- [ ] All forms properly labeled
- [ ] All images have alt text
- [ ] Keyboard navigation works throughout app
- [ ] Focus indicators visible
- [ ] Proper heading hierarchy

## Talking Points
- "16% of users have disabilities - accessibility is not optional"
- "These fixes improve UX for everyone, not just users with disabilities"
- "Copilot helps bake accessibility in from the start"

## Demo Variations

**Short (3 min)**: Fix one critical issue (e.g., missing form labels)
**Medium (5 min)**: Audit and fix one component completely
**Long (7 min)**: Comprehensive audit with before/after comparison
```

---

### New Prompt 3: `demo-performance-optimization.prompt.md`

```yaml
---
mode: 'agent'
description: 'Identify and fix performance bottlenecks'
estimatedTime: '5-7 minutes'
prerequisites: ['App running', 'Basic understanding of React performance']
bestFor: 'Performance optimization, technical deep-dives'
tools: ['changes', 'codebase', 'editFiles', 'runCommands', 'search', 'usages']
---

# Performance Optimization Demo

## Objective
Show how Copilot can identify and resolve performance issues in React applications.

## Common Performance Issues to Address

### Issue 1: Unnecessary Re-renders
**Symptoms**: Components re-rendering when props haven't changed

**Analysis**:
1. Identify components that render frequently
2. Check for:
   - Missing React.memo
   - Inline function definitions in props
   - Object/array creation in render

**Fixes**:
1. Wrap components in React.memo
2. Use useCallback for function props
3. Use useMemo for computed values
4. Move static objects outside component

---

### Issue 2: Large Bundle Size
**Symptoms**: Slow initial load, large JavaScript bundles

**Analysis**:
1. Check Vite build output
2. Identify large dependencies
3. Look for lazy-loading opportunities

**Fixes**:
1. Code-split routes with React.lazy
2. Lazy-load heavy components
3. Use dynamic imports for large libraries
4. Remove unused dependencies

---

### Issue 3: Inefficient API Calls
**Symptoms**: Multiple calls for same data, no caching

**Analysis**:
1. Check for duplicate API calls
2. Verify React Query cache configuration
3. Look for missing data deduplication

**Fixes**:
1. Implement proper React Query caching
2. Add stale-while-revalidate patterns
3. Batch related requests
4. Add pagination where appropriate

---

## Implementation Workflow

### Step 1: Profiling
```bash
# Build for production
npm run build --workspace=frontend

# Check bundle sizes
ls -lh frontend/dist/assets/*.js

# Identify large components (use React DevTools Profiler)
```

### Step 2: Prioritization
Focus on:
1. Components that render frequently
2. Routes with large bundles
3. API calls in hot paths

### Step 3: Implementation
Apply fixes in order of impact:
1. Fix unnecessary re-renders (immediate impact)
2. Add code-splitting (reduces initial load)
3. Optimize API calls (reduces data transfer)

### Step 4: Validation
```bash
# Re-build and compare
npm run build --workspace=frontend

# Check improvements:
# - Bundle size reduction
# - Lighthouse scores
# - React DevTools Profiler
```

## Success Criteria
- [ ] Bundle size reduced by >10%
- [ ] Eliminated unnecessary re-renders
- [ ] Reduced API calls
- [ ] Lighthouse performance score >90

## Talking Points
- "Performance is a feature, not an afterthought"
- "Small optimizations compound into significant UX improvements"
- "Copilot helps catch performance issues during development"
```

---

## 🎯 Prompt Template Standard

All new prompts should follow this structure:

```yaml
---
mode: 'agent' | 'ask' | 'plan'
description: 'One-sentence description'
estimatedTime: 'X-Y minutes'
prerequisites: ['List', 'of', 'requirements']
bestFor: 'Audience or use case'
tools: ['list', 'of', 'tools']
---

# Prompt Title

## Objective
Clear statement of what this achieves

## Context
Background information needed

## Implementation Steps
Numbered, actionable steps

## Validation
How to verify success

## Success Criteria
Checklist of completion requirements

## Talking Points
Key messages for presenters

## Backup Plan
What to do if things go wrong
```

---

## ✅ Implementation Checklist

### For Each Enhanced Prompt
- [ ] Add YAML frontmatter with timing
- [ ] Include validation steps
- [ ] Add success criteria
- [ ] Include talking points
- [ ] Document backup plans
- [ ] Test in fresh environment
- [ ] Verify timing estimates
- [ ] Update demo guide references

### For Each New Prompt
- [ ] Follow template standard
- [ ] Write clear objective
- [ ] Define prerequisites
- [ ] Include multiple complexity options (short/medium/long)
- [ ] Add presenter guidance
- [ ] Test with different models
- [ ] Document in demo guide
- [ ] Announce to presenters

---

*These enhancements ensure prompts are reliable, predictable, and presenter-friendly.*

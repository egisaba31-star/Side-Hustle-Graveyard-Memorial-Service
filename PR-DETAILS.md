## Overview

This PR introduces two smart contracts that humorously track and commemorate abandoned entrepreneurial ventures on the Stacks blockchain. The contracts provide practical functionality while acknowledging the reality of unfinished side hustles.

## Contracts Implemented

### 1. Domain Name Hoarding Intervention System (`domain-name-hoarding-intervention-system.clar`)

**Purpose:** Monitors domain name purchases and sends intervention alerts when spending exceeds your coffee budget.

**Key Features:**
- Register and track domain names with annual renewal costs
- Set personalized coffee budget thresholds
- Calculate monthly domain costs from annual fees
- Track domain status (active, abandoned, warning)
- Generate intervention alerts when spending exceeds budget
- Calculate severity of overspending as percentage
- Comprehensive user spending statistics

**Main Functions:**
- `register-domain` - Register a new domain with cost tracking
- `set-coffee-budget` - Set personal monthly spending threshold
- `needs-intervention` - Check if spending exceeds budget
- `get-intervention-message` - Get detailed spending analysis
- `abandon-domain` - Mark domains as abandoned
- `renew-domain` - Update renewal dates

**Contract Statistics:**
- 279 lines of Clarity code
- 10 read-only functions
- 6 public functions
- Multiple data maps for comprehensive tracking

### 2. Tutorial Hell Escape Velocity Meter (`tutorial-hell-escape-velocity-meter.clar`)

**Purpose:** Measures productivity by tracking tutorials started versus projects actually shipped, calculating "escape velocity" from tutorial consumption.

**Key Features:**
- Log tutorial courses with cost and progress tracking
- Record shipped projects with repository links
- Calculate escape velocity (projects shipped vs tutorials started)
- Track tutorial completion rates
- Monitor productivity scores
- Provide encouragement based on progress
- Distinguish between projects based on tutorials vs original work

**Main Functions:**
- `add-tutorial` - Register a new tutorial course
- `ship-project` - Record a shipped project
- `start-project` - Begin tracking a new project
- `complete-tutorial` - Mark tutorial as completed
- `calculate-escape-velocity` - Get productivity percentage
- `get-encouragement` - Receive motivational feedback

**Contract Statistics:**
- 425 lines of Clarity code
- 9 read-only functions
- 7 public functions
- Tracks both learning and building activities

## Technical Implementation

**Language:** Clarity (Stacks blockchain smart contract language)

**Architecture:**
- Clean separation of read-only and public functions
- Comprehensive error handling with custom error codes
- Efficient data structures using maps and variables
- Status constants for type safety
- Default values for graceful data access

**Data Structures:**
- Principal-based ownership tracking
- Incremental ID systems for resources
- User statistics aggregation
- Optional types for nullable fields
- Block height timestamps

## Testing & Validation

✅ All contracts pass `clarinet check`  
✅ Syntax validated  
✅ 5 warnings (unchecked data) - acceptable for input validation  
✅ Both contracts successfully compile

## Code Quality

- Consistent naming conventions
- Comprehensive inline documentation
- Clear function purposes
- Proper error handling
- No cross-contract dependencies
- Type-safe implementations

## Use Cases

**Domain Intervention System:**
- Track personal domain portfolios
- Set spending accountability measures  
- Identify unused domain investments
- Make informed renewal decisions

**Tutorial Velocity Meter:**
- Measure learning vs building ratio
- Track education investment ROI
- Encourage project completion
- Identify tutorial consumption patterns
- Celebrate shipping milestones

## Future Enhancements

Potential additions (not in current scope):
- Integration between both contracts
- NFT badges for achievements  
- Community leaderboards
- Automated renewal reminders
- Tutorial recommendation engine

## Breaking Changes

None - initial implementation.

## Dependencies

- Clarinet development framework
- Stacks blockchain
- No external contract dependencies

---

**Lines of Code:** 704 total (279 + 425)  
**Contract Count:** 2  
**Test Files:** 2 TypeScript test files generated  
**Documentation:** Comprehensive README included on main branch

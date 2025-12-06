#!/bin/bash

# Output file defined
OUT="test_output.txt"

# Clear previous output file to start fresh
rm -f $OUT
touch $OUT

# Helper function to print to both console and file
log() {
    echo "$1" | tee -a $OUT
}

# Clean previous builds
rm -f src/*.o src/*.hi tests/*.o tests/*.hi blackjack_game unit_tests tests/*.tmp

log "------------------------------------------------"
log " 1. COMPILING"
log "------------------------------------------------"

# Compile Game
# We redirect stderr to stdout (2>&1) so errors are captured in the file too
ghc -isrc src/Main.hs -o blackjack_game 2>&1 | tee -a $OUT
if [ ${PIPESTATUS[0]} -ne 0 ]; then
    log "Game Build Failed"
    exit 1
fi

# Compile Tests
ghc -isrc tests/TestRunner.hs -o unit_tests 2>&1 | tee -a $OUT
if [ ${PIPESTATUS[0]} -ne 0 ]; then
    log "Tests Build Failed"
    exit 1
fi

log "------------------------------------------------"
log " 2. RUNNING 50 UNIT TESTS"
log "------------------------------------------------"
./unit_tests | tee -a $OUT
if [ ${PIPESTATUS[0]} -ne 0 ]; then
    log "Unit Tests Failed!"
    exit 1
fi

log "------------------------------------------------"
log " 3. RUNNING INTEGRATION TESTS (5 SCENARIOS)"
log "------------------------------------------------"

# 1. IMMEDIATE STAND
./blackjack_game 42 < tests/inputs/1_stand.txt > tests/res_1.tmp
cat tests/res_1.tmp >> $OUT # Append game output to log file
if grep -q "Player stands" tests/res_1.tmp && grep -q "Final" tests/res_1.tmp; then
    log "[PASS] Scenario 1: Immediate Stand"
else
    log "[FAIL] Scenario 1 Failed"
    exit 1
fi

# 2. HIT THEN STAND
./blackjack_game 42 < tests/inputs/2_hit_stand.txt > tests/res_2.tmp
cat tests/res_2.tmp >> $OUT
if grep -q "Player hits" tests/res_2.tmp && grep -q "Player stands" tests/res_2.tmp; then
    log "[PASS] Scenario 2: Hit then Stand"
else
    log "[FAIL] Scenario 2 Failed"
    exit 1
fi

# 3. FORCED BUST
./blackjack_game 999 < tests/inputs/3_bust.txt > tests/res_3.tmp
cat tests/res_3.tmp >> $OUT
if grep -q "Player busts" tests/res_3.tmp; then
    log "[PASS] Scenario 3: Player Bust Logic"
else
    log "[FAIL] Scenario 3 Failed"
    exit 1
fi

# 4. CASE SENSITIVITY
./blackjack_game 42 < tests/inputs/4_case_sensitivity.txt > tests/res_4.tmp
cat tests/res_4.tmp >> $OUT
if grep -q "Player hits" tests/res_4.tmp && grep -q "Player stands" tests/res_4.tmp; then
    log "[PASS] Scenario 4: Uppercase Inputs (H/S)"
else
    log "[FAIL] Scenario 4 Failed"
    exit 1
fi

# 5. INPUT RESILIENCE
./blackjack_game 42 < tests/inputs/5_bad_input.txt > tests/res_5.tmp
cat tests/res_5.tmp >> $OUT
if grep -q "Invalid input" tests/res_5.tmp && grep -q "Final" tests/res_5.tmp; then
    log "[PASS] Scenario 5: Bad Input Handling"
else
    log "[FAIL] Scenario 5 Failed"
    exit 1
fi

# Cleanup
rm tests/*.tmp

log "------------------------------------------------"
log "ALL SYSTEMS NOMINAL. OUTPUT SAVED TO $OUT"
log "------------------------------------------------"
module Main where

import BlackjackLogic
import System.Exit (exitFailure, exitSuccess)
import Data.IORef (newIORef, readIORef, writeIORef, IORef)

-- =========================================================================
--  TESTING FRAMEWORK
-- =========================================================================

type TestState = IORef Int

incrementTest :: TestState -> IO ()
incrementTest ref = do
    val <- readIORef ref
    writeIORef ref (val + 1)

getTestCount :: TestState -> IO Int
getTestCount ref = readIORef ref

passMsg :: Int -> String -> String
passMsg num name = "[PASS " ++ show num ++ "] " ++ name

failMsg :: String -> String -> String -> String
failMsg name expected actual = 
    "\n[FAIL] " ++ name ++ 
    "\n   Expected: " ++ show expected ++
    "\n   Actual:   " ++ show actual

assertEqual :: (Eq a, Show a) => TestState -> String -> a -> a -> IO ()
assertEqual state name expected actual = do
    incrementTest state
    count <- getTestCount state
    if expected == actual then putStrLn (passMsg count name)
    else do
        putStrLn (failMsg name (show expected) (show actual))
        exitFailure

assertBool :: TestState -> String -> Bool -> IO ()
assertBool state name condition = do
    incrementTest state
    count <- getTestCount state
    if condition then putStrLn (passMsg count name)
    else do
        putStrLn ("\n[FAIL] " ++ name ++ " returned False")
        exitFailure

-- =========================================================================
--  50 ROBUST TEST CASES
-- =========================================================================

main :: IO ()
main = do
    counter <- newIORef 0
    putStrLn "=========================================="
    putStrLn " EXECUTING 50+ ROBUST TEST CASES"
    putStrLn "=========================================="

    -- 1. CARD RANK VALUES (13 Tests)
    assertEqual counter "Two is 2" 2 (cardValue (Card Two Hearts))
    assertEqual counter "Three is 3" 3 (cardValue (Card Three Hearts))
    assertEqual counter "Four is 4" 4 (cardValue (Card Four Hearts))
    assertEqual counter "Five is 5" 5 (cardValue (Card Five Hearts))
    assertEqual counter "Six is 6" 6 (cardValue (Card Six Hearts))
    assertEqual counter "Seven is 7" 7 (cardValue (Card Seven Hearts))
    assertEqual counter "Eight is 8" 8 (cardValue (Card Eight Hearts))
    assertEqual counter "Nine is 9" 9 (cardValue (Card Nine Hearts))
    assertEqual counter "Ten is 10" 10 (cardValue (Card Ten Hearts))
    assertEqual counter "Jack is 10" 10 (cardValue (Card Jack Hearts))
    assertEqual counter "Queen is 10" 10 (cardValue (Card Queen Hearts))
    assertEqual counter "King is 10" 10 (cardValue (Card King Hearts))
    assertEqual counter "Ace is 11" 11 (cardValue (Card Ace Hearts))

    -- 2. STRING REPRESENTATION (4 Tests)
    assertEqual counter "Ten of Hearts" "10H" (show (Card Ten Hearts))
    assertEqual counter "Ace of Spades" "AS" (show (Card Ace Spades))
    assertEqual counter "Two of Diamonds" "2D" (show (Card Two Diamonds))
    assertEqual counter "King of Clubs" "KC" (show (Card King Clubs))

    -- 3. HAND CALCULATION (12 Tests)
    let hand1 = [Card Two Hearts, Card Three Diamonds] 
    assertEqual counter "Hand: 5" 5 (getHandValue hand1)
    
    let hand2 = [Card Ten Hearts, Card King Diamonds]
    assertEqual counter "Hand: 20" 20 (getHandValue hand2)
    
    let hand3 = [Card Ace Hearts, Card Five Diamonds] 
    assertEqual counter "Soft: 16" 16 (getHandValue hand3)
    
    let hand4 = [Card Ace Hearts, Card King Diamonds, Card Five Spades] 
    assertEqual counter "Hard: 16" 16 (getHandValue hand4)
    
    let hand5 = [Card Ace Hearts, Card Ace Diamonds]
    assertEqual counter "Two Aces" 12 (getHandValue hand5)
    
    let hand6 = [Card Ace Hearts, Card Ace Diamonds, Card Ace Clubs]
    assertEqual counter "Three Aces" 13 (getHandValue hand6)
    
    let hand7 = [Card Ace Hearts, Card Ace Diamonds, Card Ace Clubs, Card Ace Spades]
    assertEqual counter "Four Aces" 14 (getHandValue hand7)
    
    let hand8 = [Card Ace Hearts, Card Ace Diamonds, Card Ace Clubs, Card Ace Spades, Card King Hearts]
    assertEqual counter "4 Aces + K" 14 (getHandValue hand8)
    
    let hand9 = [Card Ace Hearts, Card Nine Diamonds, Card Ace Spades]
    assertEqual counter "A-9-A (21)" 21 (getHandValue hand9)
    
    let hand10 = [Card King Hearts, Card King Diamonds, Card King Clubs]
    assertEqual counter "Bust 30" 30 (getHandValue hand10)
    
    let hand11 = []
    assertEqual counter "Empty Hand" 0 (getHandValue hand11)
    
    let hand12 = [Card Two Hearts, Card Two Diamonds, Card Two Clubs, Card Two Spades]
    assertEqual counter "Four Twos" 8 (getHandValue hand12)

    -- 4. DEALER AI (5 Tests)
    let deckGive2 = [Card Two Clubs]
    
    let d15 = [Card Ten Hearts, Card Five Diamonds]
    let (res15, _, _) = dealerAI d15 deckGive2
    assertEqual counter "AI: Hit on 15" 17 (getHandValue res15)
    
    let d16 = [Card Ten Hearts, Card Six Diamonds]
    let (res16, _, _) = dealerAI d16 deckGive2
    assertEqual counter "AI: Hit on 16" 18 (getHandValue res16)
    
    let d17 = [Card Ten Hearts, Card Seven Diamonds]
    let (res17, _, _) = dealerAI d17 deckGive2
    assertEqual counter "AI: Stand on 17" 17 (getHandValue res17)
    
    let d18 = [Card Ten Hearts, Card Eight Diamonds]
    let (res18, _, _) = dealerAI d18 deckGive2
    assertEqual counter "AI: Stand on 18" 18 (getHandValue res18)
    
    let dSoft17 = [Card Ace Hearts, Card Six Diamonds]
    let (resSoft17, _, _) = dealerAI dSoft17 deckGive2
    assertEqual counter "AI: Stand Soft 17" 17 (getHandValue resSoft17)

    -- 5. GAME OUTCOMES (10 Tests)
    assertEqual counter "Player Bust" PlayerBusted 
        (determineResult [Card Ten Hearts, Card Ten Diamonds, Card Two Spades] [Card Two Hearts, Card Two Diamonds])
        
    assertEqual counter "Dealer Bust" DealerBusted 
        (determineResult [Card Ten Hearts, Card Eight Diamonds] [Card Ten Spades, Card Ten Clubs, Card Two Diamonds])
        
    assertEqual counter "Push 20" Push 
        (determineResult [Card Ten Hearts, Card Ten Diamonds] [Card Ten Spades, Card Ten Clubs])
        
    assertEqual counter "Push 21" Push 
        (determineResult [Card Ace Hearts, Card Ten Diamonds] [Card Ace Spades, Card Ten Clubs])
        
    assertEqual counter "Player Win 20vs19" PlayerWin 
        (determineResult [Card Ten Hearts, Card Ten Diamonds] [Card Ten Spades, Card Nine Clubs])
        
    assertEqual counter "Player Win BJvs20" PlayerWin 
        (determineResult [Card Ace Hearts, Card Ten Diamonds] [Card Ten Spades, Card Ten Clubs])
        
    assertEqual counter "Dealer Win 19vs20" DealerWin 
        (determineResult [Card Ten Hearts, Card Nine Diamonds] [Card Ten Spades, Card Ten Clubs])
        
    assertEqual counter "Dealer Win 18vs19" DealerWin 
        (determineResult [Card Ten Hearts, Card Eight Diamonds] [Card Ten Spades, Card Nine Clubs])
        
    assertEqual counter "Player Win 21vs17" PlayerWin 
        (determineResult [Card Ace Hearts, Card Ten Diamonds] [Card Ten Spades, Card Seven Clubs])
        
    assertEqual counter "Dealer Win BustvsBust" PlayerBusted 
        (determineResult [Card Ten Hearts, Card Ten Diamonds, Card Two Spades] [Card Ten Spades, Card Ten Clubs, Card Two Clubs])

    -- 6. INVARIANTS (6 Tests)
    let deck = initializeDeck
    assertEqual counter "Deck Size 52" 52 (length deck)
    
    -- Fixed: Use pattern matching instead of 'head'
    case deck of
        (x:_) -> assertEqual counter "Deck First 2H" (Card Two Hearts) x
        [] -> assertBool counter "Deck Empty" False

    -- Fixed: Use pattern matching instead of 'last'
    case reverse deck of
        (x:_) -> assertEqual counter "Deck Last AS" (Card Ace Spades) x
        [] -> assertBool counter "Deck Empty" False
    
    let s1 = shuffleDeck 12345 deck
    let s2 = shuffleDeck 12345 deck
    let s3 = shuffleDeck 99999 deck
    
    assertEqual counter "Shuffle Preserves Size" 52 (length s1)
    assertEqual counter "Shuffle Deterministic" s1 s2
    assertBool counter "Shuffle Variance" (s1 /= s3)

    putStrLn "=========================================="
    putStrLn " SUCCESS: ALL 50 TESTS PASSED"
    putStrLn "=========================================="
    exitSuccess
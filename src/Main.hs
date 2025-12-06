module Main where

import System.CPUTime (getCPUTime)
import System.Environment (getArgs)
import System.IO (hFlush, stdout)
import BlackjackLogic

-- IO Helpers
prompt :: String -> IO String
prompt text = do
    putStrLn text
    getLine

printHand :: String -> [Card] -> IO ()
printHand owner hand = do
    let val = getHandValue hand
    putStrLn $ owner ++ "'s hand: " ++ unwords (map show hand) ++ " (value: " ++ show val ++ ")"

displayResult :: GameResult -> IO ()
displayResult result = case result of
    PlayerBusted -> putStrLn "Player busts! Dealer wins."
    DealerBusted -> putStrLn "Dealer busts! Player wins!"
    PlayerWin    -> putStrLn "Player wins!"
    DealerWin    -> putStrLn "Dealer wins!"
    Push         -> putStrLn "It's a push (tie)!"

-- Player Loop
playerTurnIO :: [Card] -> [Card] -> Card -> IO ([Card], [Card])
playerTurnIO hand deck dealerVisible = do
    printHand "Player" hand
    putStrLn $ "Dealer's visible card: " ++ show dealerVisible
    
    action <- prompt "Would you like to (h)it or (s)tand?"
    case action of
        -- UPDATED: Accepts uppercase H/S for robustness
        x | x `elem` ["h", "H"] -> case deck of
            (newCard:restDeck) -> do
                putStrLn $ "Player hits and receives: " ++ show newCard
                let newHand = hand ++ [newCard]
                if getHandValue newHand > 21 then do
                    printHand "Player" newHand
                    return (newHand, restDeck)
                else
                    playerTurnIO newHand restDeck dealerVisible
            [] -> return (hand, deck)
        
        x | x `elem` ["s", "S"] -> do
            putStrLn "Player stands."
            return (hand, deck)
        
        _ -> do 
            putStrLn "Invalid input."
            playerTurnIO hand deck dealerVisible

runGame :: Int -> IO ()
runGame seed = do
    putStrLn $ "Starting Game with Seed: " ++ show seed
    let deck = shuffleDeck seed initializeDeck
    let (p1:d1:p2:d2:restDeck) = deck
    let pHand = [p1, p2]
    let dHand = [d1, d2]

    if getHandValue pHand == 21 then
        displayResult (determineResult pHand dHand)
    else do
        (finalPHand, deckAfterPlayer) <- playerTurnIO pHand restDeck d2
        
        if getHandValue finalPHand > 21 then
             displayResult PlayerBusted
        else do
            putStrLn $ "Dealer reveals hidden card: " ++ show d1
            let (finalDHand, _, drawnCards) = dealerAI dHand deckAfterPlayer
            mapM_ (\c -> putStrLn $ "Dealer hits and receives: " ++ show c) (reverse drawnCards)
            
            printHand "Player Final" finalPHand
            printHand "Dealer Final" finalDHand
            displayResult (determineResult finalPHand finalDHand)

main :: IO ()
main = do
    args <- getArgs
    seed <- case args of
        (x:_) -> return (read x :: Int)
        [] -> do
            t <- getCPUTime
            return (fromIntegral t :: Int)
    runGame seed
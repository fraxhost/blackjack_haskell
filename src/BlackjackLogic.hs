module BlackjackLogic where

-- DATA TYPES
data Suit = Hearts | Diamonds | Clubs | Spades
  deriving (Show, Eq, Enum)

data Rank = Two | Three | Four | Five | Six | Seven | Eight | Nine | Ten 
          | Jack | Queen | King | Ace
  deriving (Show, Eq, Enum)

data Card = Card { rank :: Rank, suit :: Suit }
  deriving (Eq)

instance Show Card where
  show (Card r s) = showRank r ++ showSuit s

showRank :: Rank -> String
showRank r = case r of
  Two -> "2"; Three -> "3"; Four -> "4"; Five -> "5"; Six -> "6"; 
  Seven -> "7"; Eight -> "8"; Nine -> "9"; Ten -> "10"; 
  Jack -> "J"; Queen -> "Q"; King -> "K"; Ace -> "A"

showSuit :: Suit -> String
showSuit s = case s of
  Hearts -> "H"; Diamonds -> "D"; Clubs -> "C"; Spades -> "S"

data GameResult = PlayerBusted | DealerBusted | PlayerWin | DealerWin | Push
    deriving (Show, Eq)

-- LOGIC
cardValue :: Card -> Int
cardValue (Card r _) = case r of
  Jack -> 10; Queen -> 10; King -> 10; Ace -> 11; _ -> fromEnum r + 2

getHandValue :: [Card] -> Int
getHandValue hand = 
    let rawTotal = sum (map cardValue hand)
        aceCount = length (filter (\c -> rank c == Ace) hand)
    in adjustForAces rawTotal aceCount

adjustForAces :: Int -> Int -> Int
adjustForAces total aces
  | total > 21 && aces > 0 = adjustForAces (total - 10) (aces - 1)
  | otherwise = total

initializeDeck :: [Card]
initializeDeck = [Card r s | s <- [Hearts .. Spades], r <- [Two .. Ace]]

-- PRNG
nextRand :: Int -> Int
nextRand entropy = (1103515245 * entropy + 12345) `mod` 2147483648

shuffleDeck :: Int -> [Card] -> [Card]
shuffleDeck _ [] = []
shuffleDeck entropy deck = 
    let len = length deck
        randIndex = entropy `mod` len
        (first, rest) = splitAt randIndex deck
    in case rest of
        (pickedCard:others) -> pickedCard : shuffleDeck (nextRand entropy) (first ++ others)
        [] -> []

dealerAI :: [Card] -> [Card] -> ([Card], [Card], [Card])
dealerAI hand deck = 
    if getHandValue hand < 17 then
        case deck of
            (newCard:restDeck) -> 
                let (finalHand, finalDeck, drawnCards) = dealerAI (hand ++ [newCard]) restDeck
                in (finalHand, finalDeck, newCard : drawnCards)
            [] -> (hand, deck, [])
    else
        (hand, deck, [])

determineResult :: [Card] -> [Card] -> GameResult
determineResult pHand dHand
    | pScore > 21 = PlayerBusted
    | dScore > 21 = DealerBusted
    | pScore > dScore = PlayerWin
    | dScore > pScore = DealerWin
    | otherwise = Push
  where
    pScore = getHandValue pHand
    dScore = getHandValue dHand
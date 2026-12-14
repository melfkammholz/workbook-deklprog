module Cards
  ( Suit (..)
  , Rank (..)
  , Card (..)
  , Deck
  , Hand
  , Player (..)
  , Pretty (..)
  , fullDeck
  , shuffle
  , draw
  , getValue
  , gameOver
  , playBank
  , winner
  ) where

import Data.Char (chr)
import System.Random (randomRIO)

data Suit = Spades | Hearts | Diamonds | Clubs
  deriving (Eq, Show, Enum, Bounded)

data Rank = Two | Three | Four | Five | Six | Seven | Eight | Nine | Ten
          | Jack | Queen | King | Ace
  deriving (Eq, Ord, Show, Enum, Bounded)

data Card = Card Rank Suit
  deriving (Eq, Show)

type Deck = [Card]

-- | The cards a player holds, the most recently drawn one first.
type Hand = [Card]

data Player = Bank | Guest
  deriving (Eq, Show)

class Pretty a where
  pretty :: a -> String

-- | A card as its Unicode playing card (block U+1F0A0).
instance Pretty Card where
  pretty (Card r s) = [chr (0x1F0A0 + 16 * fromEnum s + offset r)]
    where
      offset Ace   = 1
      offset Jack  = 11
      offset Queen = 13  -- 12 is the knight, which Black Jack does not use
      offset King  = 14
      offset rank  = fromEnum rank + 2

instance Pretty a => Pretty [a] where
  pretty = unwords . map pretty

-- | All 52 cards, sorted.
fullDeck :: Deck
fullDeck = [Card r s | s <- [minBound ..], r <- [minBound ..]]

-- | The same cards in a random order.
shuffle :: Deck -> IO Deck
shuffle [] = return []
shuffle cards = do
  i <- randomRIO (0, length cards - 1)
  let (before, card : after) = splitAt i cards
  (card :) <$> shuffle (before ++ after)

-- | Moves the top card of the deck into the hand. An empty deck changes nothing.
draw :: Deck -> Hand -> (Deck, Hand)
draw [] hand = ([], hand)
draw (card : deck) hand = (deck, card : hand)

-- | Number cards count their number, face cards 10, an ace 11, or 1 if 11 would
-- take the hand over 21.
getValue :: Hand -> Int
getValue hand = lower (sum (map value hand)) (length [() | Card Ace _ <- hand])
  where
    value (Card r _)
      | r == Ace = 11
      | r >= Jack = 10
      | otherwise = fromEnum r + 2
    lower v aces
      | v > 21 && aces > 0 = lower (v - 10) (aces - 1)
      | otherwise = v

-- | With 21 or more, drawing cannot help any more.
gameOver :: Hand -> Bool
gameOver hand = getValue hand >= 21

-- | The bank draws from the deck until it has at least 17.
playBank :: Deck -> Hand
playBank deck = go deck []
  where
    go d hand
      | getValue hand >= 17 || null d = hand
      | otherwise = uncurry go (draw d hand)

-- | Who wins, given the guest's hand and the bank's. Ties go to the bank.
winner :: Hand -> Hand -> Player
winner guest bank
  | g > 21    = Bank
  | b > 21    = Guest
  | g > b     = Guest
  | otherwise = Bank
  where
    g = getValue guest
    b = getValue bank

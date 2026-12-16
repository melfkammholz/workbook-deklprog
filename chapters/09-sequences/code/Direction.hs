module Direction where

data Direction = North | East | South | West
  deriving (Eq, Show)

instance Enum Direction where
#ifdef TEMPLATE
  fromEnum = undefined
  toEnum = undefined
#else
  fromEnum North = 0
  fromEnum East  = 1
  fromEnum South = 2
  fromEnum West  = 3

  toEnum 0 = North
  toEnum 1 = East
  toEnum 2 = South
  toEnum 3 = West
  toEnum _ = error "toEnum: not a direction"

  -- The defaults do not know where the type ends.
  enumFrom d = enumFromTo d maxBound
  enumFromThen d e
    | fromEnum e >= fromEnum d = enumFromThenTo d e maxBound
    | otherwise                = enumFromThenTo d e minBound
#endif

instance Bounded Direction where
#ifdef TEMPLATE
  minBound = undefined
  maxBound = undefined
#else
  minBound = North
  maxBound = West
#endif

turnLeft :: Direction -> Direction
#ifdef TEMPLATE
turnLeft = undefined
#else
turnLeft d
  | d == minBound = maxBound
  | otherwise     = pred d
#endif

turnRight :: Direction -> Direction
#ifdef TEMPLATE
turnRight = undefined
#else
turnRight d
  | d == maxBound = minBound
  | otherwise     = succ d
#endif

allDirections :: [Direction]
#ifdef TEMPLATE
allDirections = undefined
#else
allDirections = [minBound ..]
#endif

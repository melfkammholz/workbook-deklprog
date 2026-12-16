import Control.Exception (ErrorCall, evaluate, try)
import Workbook.Check
import Direction

directions :: [Direction]
directions = [North, East, South, West]

-- Does evaluating the direction end in a call of error?
isError :: Direction -> IO Bool
isError d = either (const True) (const False) <$> (try (evaluate d) :: IO (Either ErrorCall Direction))

main :: IO ()
main = runChecks
  [ eq "map fromEnum [North, East, South, West] = [0, 1, 2, 3]" (map fromEnum directions) [0 .. 3]
  , eq "map toEnum [0, 1, 2, 3] = [North, East, South, West]"   (map toEnum [0 .. 3]) directions
  , eq "succ North = East"                (succ North) East
  , eq "pred West = South"                (pred West) South
  , checkIO "succ West and pred North are errors" $ do
      -- The first line keeps a missing instance from passing.
      ok <- evaluate (succ South == West && pred East == North)
      a <- isError (succ West)
      b <- isError (pred North)
      pure (ok && a && b)
  , eq "[North ..] = [North, East, South, West]" (take 5 [North ..]) directions
  , eq "[South ..] = [South, West]"       (take 5 [South ..]) [South, West]
  , eq "[North, South ..] = [North, South]" (take 5 [North, South ..]) [North, South]
  , eq "[West, South ..] = [West, South, East, North]" (take 5 [West, South ..]) [West, South, East, North]
  , eq "[East .. West] = [East, South, West]" (take 5 [East .. West]) [East, South, West]
  , eq "minBound = North"                 minBound North
  , eq "maxBound = West"                  maxBound West
  , eq "map turnRight [North, East, South, West]" (map turnRight directions) [East, South, West, North]
  , eq "map turnLeft [North, East, South, West]"  (map turnLeft directions) [West, North, East, South]
  , eq "allDirections"                    (take 5 allDirections) directions
  ]

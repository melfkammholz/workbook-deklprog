import Workbook.Check
import Workbook.Console
import ReadInt

-- Reads with this input and compares the result.
reads' :: String -> IO a -> (a -> Bool) -> String -> Check
reads' name act ok input = checkIO name $ do
  (r, _) <- withConsole input act
  pure (maybe False ok r)

main :: IO ()
main = runChecks
  [ reads' "readInt with input 42 == 42" readInt (== 42) "42\n"
  , reads' "readInt with input -7 == -7" readInt (== (-7)) "-7\n"
  , reads' "readInt with input 0 == 0" readInt (== 0) "0\n"
  , reads' "readInt reads one line: twice on \"3\\n4\\n\" == (3, 4)"
      ((,) <$> readInt <*> readInt) (== (3, 4)) "3\n4\n"
  ]

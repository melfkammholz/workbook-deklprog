import Workbook.Check
import SumFile

-- Writes a file with this text and sums it.
sums :: String -> String -> Int -> Check
sums name text expected = checkIO name $ do
  writeFile "sumfile-test.txt" text
  n <- sumFile "sumfile-test.txt"
  pure (n == expected)

main :: IO ()
main = runChecks
  [ sums "sumFile on \"1\\n2\\n3\\n\" == 6" "1\n2\n3\n" 6
  , sums "sumFile on \"42\\n\" == 42" "42\n" 42
  , sums "sumFile on \"\" == 0" "" 0
  , sums "sumFile on \"5\\n10\" (no newline at the end) == 15" "5\n10" 15
  , sums "sumFile on \"100\\n0\\n23\\n\" == 123" "100\n0\n23\n" 123
  ]

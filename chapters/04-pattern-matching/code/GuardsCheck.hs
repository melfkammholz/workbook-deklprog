import Workbook.Check
import Guards

main :: IO ()
main = runChecks
  [ eq "grade 100 = \"sehr gut\""       (grade 100) "sehr gut"
  , eq "grade 90 = \"sehr gut\""        (grade 90) "sehr gut"
  , eq "grade 89 = \"bestanden\""       (grade 89) "bestanden"
  , eq "grade 50 = \"bestanden\""       (grade 50) "bestanden"
  , eq "grade 49 = \"nicht bestanden\"" (grade 49) "nicht bestanden"
  , prop "sign n = signum n"            $ \n -> sign n == signum n
  ]

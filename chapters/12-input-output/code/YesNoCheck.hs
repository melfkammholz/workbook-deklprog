import Data.List (isInfixOf)
import Workbook.Check
import Workbook.Console
import BlackJack

-- Asks "Q?" with this input: passes if the answer is the expected one and the
-- question was asked this often, else says what happened.
asks :: String -> (String -> IO Bool) -> String -> Bool -> Int -> Check
asks name f input answer times = checkIOMsg name $ do
  (r, session) <- transcript input (f "Q?")
  let n = length [l | l <- lines session, "Q?" `isInfixOf` l]
      got = maybe "kept waiting for input" (\b -> "returned " ++ show b) r
  pure $
    if r == Just answer && n == times
      then Nothing
      else Just $
        "with the input " ++ show input ++ " it should return " ++ show answer ++ " after asking "
          ++ show times ++ " time(s),\n but it " ++ got ++ " after asking " ++ show n ++ " time(s).\n"
          ++ "Session:\n" ++ session

-- How yesNoQuestion' is written: without do, with (>>=).
withoutDo :: Check
withoutDo = checkIOMsg "yesNoQuestion' uses (>>=) and no do" $ do
  ts <- definitionTokens "yesNoQuestion'" <$> sourceFile "BlackJack.hs"
  pure $
    if null ts then Just "found no definition of yesNoQuestion' in BlackJack.hs"
    else if "do" `elem` ts then Just "its definition still uses do"
    else if ">>=" `notElem` ts && "=<<" `notElem` ts then Just "its definition does not use (>>=)"
    else Nothing

main :: IO ()
main = runChecks
  [ asks "y means yes"                 yesNoQuestion  "y\n"                 True  1
  , asks "n means no"                  yesNoQuestion  "n\n"                 False 1
  , asks "an answer starting with y"   yesNoQuestion  "yes\n"               True  1
  , asks "asks again after nonsense"   yesNoQuestion  "vielleicht\n\nnein\n" False 3
  , asks "yesNoQuestion': y means yes" yesNoQuestion' "y\n"                 True  1
  , asks "yesNoQuestion': asks again"  yesNoQuestion' "x\nn\n"              False 2
  , withoutDo
  ]

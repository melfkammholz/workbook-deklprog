-- One chain of equations per law, one step per line.
-- The comment at the end of a line names the step to the next line.

#ifdef TEMPLATE
-- Functor identity: fmap id = id


-- Functor composition: fmap f . fmap g = fmap (f . g)


-- Applicative identity: pure id <*> v = v


-- Applicative composition: pure (.) <*> u <*> v <*> w = u <*> (v <*> w)


-- Homomorphism: pure f <*> pure x = pure (f x)


-- Interchange: u <*> pure y = pure ($ y) <*> u
#else
-- Functor identity: fmap id = id
fmap id (ZipList xs)    -- Definition fmap
= ZipList (map id xs)   -- Identitätsgesetz für Listen
= ZipList (id xs)       -- Definition id
= ZipList xs            -- Definition id
= id (ZipList xs)

-- Functor composition: fmap f . fmap g = fmap (f . g)
(fmap f . fmap g) (ZipList xs)    -- Definition (.)
= fmap f (fmap g (ZipList xs))    -- Definition fmap
= fmap f (ZipList (map g xs))     -- Definition fmap
= ZipList (map f (map g xs))      -- Definition (.)
= ZipList ((map f . map g) xs)    -- Kompositionsgesetz für Listen
= ZipList (map (f . g) xs)        -- Definition fmap
= fmap (f . g) (ZipList xs)

-- Applicative identity: pure id <*> v = v
pure id <*> ZipList xs                  -- Definition pure
= ZipList (repeat id) <*> ZipList xs    -- Definition (<*>)
= ZipList (zipWith ($) (repeat id) xs)  -- Hilfsaussage 1
= ZipList (map id xs)                   -- Identitätsgesetz für Listen
= ZipList (id xs)                       -- Definition id
= ZipList xs

-- Applicative composition: pure (.) <*> u <*> v <*> w = u <*> (v <*> w)
pure (.) <*> ZipList fs <*> ZipList gs <*> ZipList xs                  -- Definition pure
= ZipList (repeat (.)) <*> ZipList fs <*> ZipList gs <*> ZipList xs    -- Definition (<*>)
= ZipList (zipWith ($) (repeat (.)) fs) <*> ZipList gs <*> ZipList xs  -- Hilfsaussage 1
= ZipList (map (.) fs) <*> ZipList gs <*> ZipList xs                   -- Definition (<*>)
= ZipList (zipWith ($) (map (.) fs) gs) <*> ZipList xs                 -- Definition (<*>)
= ZipList (zipWith ($) (zipWith ($) (map (.) fs) gs) xs)               -- Hilfsaussage 2
= ZipList (zipWith ($) fs (zipWith ($) gs xs))                         -- Definition (<*>)
= ZipList fs <*> ZipList (zipWith ($) gs xs)                           -- Definition (<*>)
= ZipList fs <*> (ZipList gs <*> ZipList xs)

-- Homomorphism: pure f <*> pure x = pure (f x)
pure f <*> pure x                              -- Definition pure
= ZipList (repeat f) <*> pure x                -- Definition pure
= ZipList (repeat f) <*> ZipList (repeat x)    -- Definition (<*>)
= ZipList (zipWith ($) (repeat f) (repeat x))  -- Hilfsaussage 1
= ZipList (map f (repeat x))                   -- Hilfsaussage 3
= ZipList (repeat (f x))                       -- Definition pure
= pure (f x)

-- Interchange: u <*> pure y = pure ($ y) <*> u
ZipList fs <*> pure y                      -- Definition pure
= ZipList fs <*> ZipList (repeat y)        -- Definition (<*>)
= ZipList (zipWith ($) fs (repeat y))      -- Hilfsaussage 4
= ZipList (map ($ y) fs)                   -- Hilfsaussage 1
= ZipList (zipWith ($) (repeat ($ y)) fs)  -- Definition (<*>)
= ZipList (repeat ($ y)) <*> ZipList fs    -- Definition pure
= pure ($ y) <*> ZipList fs
#endif

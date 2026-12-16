-- One chain of equations per law and case, one step per line.
-- The comment at the end of a line names the step to the next line.

#ifdef TEMPLATE
-- Functor identity: fmap id = id


-- Functor composition: fmap f . fmap g = fmap (f . g)


-- Applicative identity: pure id <*> v = v


-- Homomorphism: pure f <*> pure x = pure (f x)
#else
-- Functor identity: fmap id = id
fmap id (Failure s)     -- Def. fmap
= Failure s             -- Def. id
= id (Failure s)

fmap id (Success x)     -- Def. fmap
= Success (id x)        -- Def. id
= Success x             -- Def. id
= id (Success x)

-- Functor composition: fmap f . fmap g = fmap (f . g)
(fmap f . fmap g) (Failure s)     -- (.)
= fmap f (fmap g (Failure s))     -- fmap
= fmap f (Failure s)              -- fmap
= Failure s                       -- fmap
= fmap (f . g) (Failure s)

(fmap f . fmap g) (Success x)     -- (.)
= fmap f (fmap g (Success x))     -- fmap
= fmap f (Success (g x))          -- fmap
= Success (f (g x))               -- (.)
= Success ((f . g) x)             -- fmap
= fmap (f . g) (Success x)

-- Applicative identity: pure id <*> v = v
pure id <*> Failure s       -- pure
= Success id <*> Failure s  -- (<*>)
= Failure s

pure id <*> Success x       -- pure
= Success id <*> Success x  -- (<*>)
= Success (id x)            -- id
= Success x

-- Homomorphism: pure f <*> pure x = pure (f x)
pure f <*> pure x          -- pure
= Success f <*> pure x     -- pure
= Success f <*> Success x  -- (<*>)
= Success (f x)            -- pure
= pure (f x)
#endif

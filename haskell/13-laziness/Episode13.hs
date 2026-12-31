-- | Episode 13: laziness.
module Main (main) where

-- | All the powers of two. The list never ends, and only the used part exists.
powers :: [Integer]
powers = iterate (* 2) 1

-- | All the prime numbers, by trial division.
primes :: [Int]
primes = 2 : filter isPrime [3, 5 ..]

isPrime :: Int -> Bool
isPrime n = all (\p -> n `mod` p /= 0) (takeWhile (\p -> p * p <= n) primes)

-- | The first power of two above a limit, without a loop counter.
firstAbove :: Integer -> [Integer]
firstAbove limit = take 1 (dropWhile (<= limit) powers)

main :: IO ()
main = do
  print (take 8 powers)
  print (firstAbove 1000)
  print (take 10 primes)

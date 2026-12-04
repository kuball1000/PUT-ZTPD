for $p in collection("db/shakespeare")/PLAY
where $p//LINE[contains(., "or not to be")]
return $p/TITLE

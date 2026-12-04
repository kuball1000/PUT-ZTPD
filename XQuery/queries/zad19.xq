let $bib := doc("db/bib/bib.xml")/bib
for $last in distinct-values($bib/book/author/last)
return
  <autor>
    <last>{$last}</last>
    {$bib/book[author/last = $last]/title}
  </autor>

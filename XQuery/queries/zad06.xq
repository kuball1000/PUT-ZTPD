for $b in doc("db/bib/bib.xml")/bib/book
for $t in $b/title
for $a in $b/author
return
  <ksiazka>
    {$a}
    {$t}
  </ksiazka>

<wynik>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  for $t in $b/title
  for $a in $b/author
  return
    <ksiazka>
      <autor>{concat($a/last, " ", $a/first)}</autor>
      <tytul>{string($t)}</tytul>
    </ksiazka>
}
</wynik>

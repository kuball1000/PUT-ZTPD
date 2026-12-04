<Data>
{
  for $l in doc("db/bib/bib.xml")/bib/book[contains(title, "Data")]/author/last
  return <nazwisko>{string($l)}</nazwisko>
}
</Data>

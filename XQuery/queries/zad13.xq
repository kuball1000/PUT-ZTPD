<Data>
{
  for $b in doc("db/bib/bib.xml")/bib/book[contains(title, "Data")]
  return (
    $b/title,
    for $l in $b/author/last
    return <nazwisko>{string($l)}</nazwisko>
  )
}
</Data>

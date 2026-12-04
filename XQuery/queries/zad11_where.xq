<DataOnTheWeb>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  where $b/title = "Data on the Web"
  return $b
}
</DataOnTheWeb>

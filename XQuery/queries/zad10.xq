<imiona>
{
  for $f in doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]/author/first
  return <imie>{string($f)}</imie>
}
</imiona>

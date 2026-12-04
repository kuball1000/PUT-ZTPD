for $b in doc("db/bib/bib.xml")/bib/book
return
  <ksiazka>
    {$b/title}
    <autorow>{count($b/author)}</autorow>
  </ksiazka>

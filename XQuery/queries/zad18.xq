let $minPrice := min(doc("db/bib/bib.xml")/bib/book/price)
return
  <najtańsze>
  {
    for $b in doc("db/bib/bib.xml")/bib/book
    where $b/price = $minPrice
    return
      <najtańsza>
        {$b/title}
        {$b/author}
      </najtańsza>
  }
  </najtańsze>

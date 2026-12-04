let $prices := doc("db/bib/bib.xml")/bib/book/price
return <różnica>{max($prices) - min($prices)}</różnica>

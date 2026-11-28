(: for $k in doc('file:///c:/Users/jkbul/Desktop/Studia/Sem_9/ZTPD/XPath-XSLT/swiat.xml')/SWIAT/KONTYNENTY/KONTYNENT
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ> :)

(: for $k in doc('file:///c:/Users/jkbul/Desktop/Studia/Sem_9/ZTPD/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ> :)

(: for $k in doc('file:///c:/Users/jkbul/Desktop/Studia/Sem_9/ZTPD/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[starts-with(NAZWA,'A')]
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ> :)

(: for $k in doc('file:///c:/Users/jkbul/Desktop/Studia/Sem_9/ZTPD/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[substring(NAZWA,1,1) = substring(STOLICA,1,1)]
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ> :)

doc('file:///c:/Users/jkbul/Desktop/Studia/Sem_9/ZTPD/XPath-XSLT/swiat.xml')//KRAJ

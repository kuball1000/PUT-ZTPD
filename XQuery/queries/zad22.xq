<wynik>
{
  for $p in collection("db/shakespeare")/PLAY
  return
    <sztuka tytul="{string($p/TITLE)}">
      <postaci>{count($p/PERSONAE//PERSONA)}</postaci>
      <aktow>{count($p/ACT)}</aktow>
      <scen>{count($p//SCENE)}</scen>
    </sztuka>
}
</wynik>

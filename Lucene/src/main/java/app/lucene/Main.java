package app.lucene;

import org.apache.lucene.analysis.Analyzer;
import org.apache.lucene.analysis.en.EnglishAnalyzer;
import org.apache.lucene.analysis.pl.PolishAnalyzer;
import org.apache.lucene.analysis.standard.StandardAnalyzer;
import org.apache.lucene.document.Document;
import org.apache.lucene.document.Field;
import org.apache.lucene.document.StringField;
import org.apache.lucene.document.TextField;
import org.apache.lucene.index.DirectoryReader;
import org.apache.lucene.index.IndexReader;
import org.apache.lucene.index.IndexWriter;
import org.apache.lucene.index.IndexWriterConfig;
import org.apache.lucene.index.StoredFields;
import org.apache.lucene.queryparser.classic.ParseException;
import org.apache.lucene.queryparser.classic.QueryParser;
import org.apache.lucene.search.IndexSearcher;
import org.apache.lucene.search.Query;
import org.apache.lucene.search.ScoreDoc;
import org.apache.lucene.search.TopDocs;
import org.apache.lucene.store.ByteBuffersDirectory;
import org.apache.lucene.store.Directory;

import java.io.IOException;

public class Main {

    private static Document buildDoc(String title, String isbn) {
        Document doc = new Document();
        doc.add(new TextField("title", title, Field.Store.YES));
        doc.add(new StringField("isbn", isbn, Field.Store.YES));
        return doc;
    }

    public static void main(String[] args) throws IOException, ParseException {
        // zad. 5a
        // Analyzer analyzer = new StandardAnalyzer();

        // zad. 9
        // Analyzer analyzer = new EnglishAnalyzer();

        // zad. 11
        Analyzer analyzer = new PolishAnalyzer();

        // zad. 5b
        Directory directory = new ByteBuffersDirectory();

        // zad. 5c
        IndexWriterConfig config = new IndexWriterConfig(analyzer);
        IndexWriter w = new IndexWriter(directory, config);

        // zad. 5d
        // w.addDocument(buildDoc("Lucene in Action", "9781473671911"));
        // w.addDocument(buildDoc("Lucene for Dummies", "9780735219090"));
        // w.addDocument(buildDoc("Managing Gigabytes", "9781982131739"));
        // w.addDocument(buildDoc("The Art of Computer Science", "9781250301695"));
        // w.addDocument(buildDoc("Dummy and yummy title", "9780525656161"));

        // zad. 11
        w.addDocument(buildDoc("Lucyna w akcji", "9780062316097"));
        w.addDocument(buildDoc("Akcje rosną i spadają", "9780385545955"));
        w.addDocument(buildDoc("Bo ponieważ", "9781501168007"));
        w.addDocument(buildDoc("Naturalnie urodzeni mordercy", "9780316485616"));
        w.addDocument(buildDoc("Druhna rodzi", "9780593301760"));
        w.addDocument(buildDoc("Urodzić się na nowo", "9780679777489"));

        // zad. 5e
        w.close();

        // zad. 6a
        // String querystr = "*:*";

        // zad. 7a
        // String querystr = "dummy";

        // zad. 7b
        // String querystr = "and";

        // zad. 12a
        // String querystr = "isbn:9780062316097";

        // zad. 12b
        // String querystr = "urodzić";

        // zad. 12c
        // String querystr = "rodzić";

        // zad. 12d
        // String querystr = "ro*";

        // zad. 12e
        // String querystr = "ponieważ";

        // zad. 12f
        // String querystr = "Lucyna AND akcja";

        // zad. 12g
        // String querystr = "akcja NOT Lucyna";

        // zad. 12h
        // String querystr = "\"naturalnie morderca\"~2";

        // zad. 12i
        // String querystr = "\"naturalnie morderca\"~1";

        // zad. 12j
        // String querystr = "\"naturalnie morderca\"~0";

        // zad. 12k
        // String querystr = "naturalne";

        // zad. 12l
        String querystr = "naturalne~";

        // zad. 6b
        Query q = new QueryParser("title", analyzer).parse(querystr);

        // zad. 6c
        int maxHits = 10;
        IndexReader reader = DirectoryReader.open(directory);
        IndexSearcher searcher = new IndexSearcher(reader);
        TopDocs docs = searcher.search(q, maxHits);
        ScoreDoc[] hits = docs.scoreDocs;

        // zad. 6d
        System.out.println("Found " + hits.length + " matching docs.");
        StoredFields storedFields = searcher.storedFields();
        for (int i = 0; i < hits.length; ++i) {
            int docId = hits[i].doc;
            Document d = storedFields.document(docId);
            System.out.println((i + 1) + ". " + d.get("isbn")
                    + "\t" + d.get("title"));
        }

        // zad. 6e
        reader.close();
        directory.close();
    }
}

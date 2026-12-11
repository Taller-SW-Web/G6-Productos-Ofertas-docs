-- Evidencia de migración YA APLICADA; no ejecutar ni incluir en migradores.
-- Proyecto slzglmtiyrzygpkiuthf; versión 20261210224257
-- Nombre: g6_h6_price_audit_private_exports_bucket_20261210
-- Copia exacta de statements consultada en supabase_migrations.schema_migrations.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM storage.buckets WHERE id = 'price-audit-exports') THEN
    IF NOT EXISTS (
      SELECT 1 FROM storage.buckets
      WHERE id = 'price-audit-exports'
        AND name = 'price-audit-exports'
        AND public IS FALSE
        AND file_size_limit = 33554432
        AND allowed_mime_types @> ARRAY['text/csv','application/pdf']::text[]
        AND cardinality(allowed_mime_types) = 2
    ) THEN
      RAISE EXCEPTION 'Existing price-audit-exports bucket configuration differs from approved contract';
    END IF;
  ELSE
    INSERT INTO storage.buckets
      (id, name, public, file_size_limit, allowed_mime_types)
    VALUES
      ('price-audit-exports', 'price-audit-exports', false, 33554432,
       ARRAY['text/csv','application/pdf']::text[]);
  END IF;
END $$;


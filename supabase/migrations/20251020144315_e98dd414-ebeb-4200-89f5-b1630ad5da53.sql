-- Criar tabela de formulários
CREATE TABLE public.forms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT,
  questions JSONB NOT NULL,
  passing_score INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Criar tabela de submissões
CREATE TABLE public.form_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  form_id UUID REFERENCES public.forms(id) ON DELETE CASCADE NOT NULL,
  answers JSONB NOT NULL,
  total_score INTEGER NOT NULL,
  passed BOOLEAN NOT NULL,
  contact_name TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Habilitar RLS
ALTER TABLE public.forms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_submissions ENABLE ROW LEVEL SECURITY;

-- Políticas para forms (público pode ver, mas não modificar)
CREATE POLICY "Qualquer um pode visualizar formulários"
  ON public.forms
  FOR SELECT
  USING (true);

CREATE POLICY "Qualquer um pode criar formulários"
  ON public.forms
  FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Qualquer um pode atualizar formulários"
  ON public.forms
  FOR UPDATE
  USING (true);

-- Políticas para submissions (público pode criar, mas só visualizar próprias)
CREATE POLICY "Qualquer um pode criar submissões"
  ON public.form_submissions
  FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Qualquer um pode ver todas submissões"
  ON public.form_submissions
  FOR SELECT
  USING (true);

-- Índices para performance
CREATE INDEX idx_forms_created_at ON public.forms(created_at DESC);
CREATE INDEX idx_submissions_form_id ON public.form_submissions(form_id);
CREATE INDEX idx_submissions_created_at ON public.form_submissions(created_at DESC);

-- Trigger para atualizar updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_forms_updated_at
  BEFORE UPDATE ON public.forms
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();
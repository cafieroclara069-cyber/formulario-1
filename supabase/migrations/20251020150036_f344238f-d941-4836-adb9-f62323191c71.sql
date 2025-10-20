-- Adicionar colunas de design ao forms
ALTER TABLE public.forms ADD COLUMN IF NOT EXISTS design_config jsonb DEFAULT '{
  "colors": {
    "primary": "hsl(221, 83%, 53%)",
    "secondary": "hsl(210, 40%, 96%)",
    "background": "hsl(0, 0%, 100%)",
    "text": "hsl(222, 47%, 11%)"
  },
  "typography": {
    "fontFamily": "Inter",
    "titleSize": "2xl",
    "textSize": "base"
  },
  "logo": null,
  "spacing": "comfortable"
}'::jsonb;

-- Criar tabela de templates
CREATE TABLE IF NOT EXISTS public.form_templates (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  thumbnail_url TEXT,
  design_config JSONB NOT NULL,
  questions JSONB NOT NULL,
  is_default BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.form_templates ENABLE ROW LEVEL SECURITY;

-- Policies para templates
CREATE POLICY "Qualquer um pode visualizar templates"
ON public.form_templates FOR SELECT
USING (true);

CREATE POLICY "Qualquer um pode criar templates"
ON public.form_templates FOR INSERT
WITH CHECK (true);

-- Trigger para updated_at
CREATE TRIGGER update_form_templates_updated_at
BEFORE UPDATE ON public.form_templates
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Criar storage bucket para imagens de formulários
INSERT INTO storage.buckets (id, name, public)
VALUES ('form-images', 'form-images', true)
ON CONFLICT (id) DO NOTHING;

-- Policies para o bucket
CREATE POLICY "Qualquer um pode ver imagens de formulários"
ON storage.objects FOR SELECT
USING (bucket_id = 'form-images');

CREATE POLICY "Qualquer um pode fazer upload de imagens"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'form-images');

CREATE POLICY "Qualquer um pode atualizar suas imagens"
ON storage.objects FOR UPDATE
USING (bucket_id = 'form-images');

CREATE POLICY "Qualquer um pode deletar imagens"
ON storage.objects FOR DELETE
USING (bucket_id = 'form-images');

-- Inserir templates padrão
INSERT INTO public.form_templates (name, description, is_default, design_config, questions) VALUES
(
  'Profissional Moderno',
  'Design limpo e profissional com cores azuis',
  true,
  '{
    "colors": {
      "primary": "hsl(221, 83%, 53%)",
      "secondary": "hsl(210, 40%, 96%)",
      "background": "hsl(0, 0%, 100%)",
      "text": "hsl(222, 47%, 11%)"
    },
    "typography": {
      "fontFamily": "Inter",
      "titleSize": "3xl",
      "textSize": "base"
    },
    "spacing": "comfortable"
  }'::jsonb,
  '[{
    "id": "1",
    "text": "Qual é o faturamento anual da sua empresa?",
    "type": "multiple-choice",
    "options": [
      {"id": "1-1", "text": "Menos de R$ 100.000", "points": 0},
      {"id": "1-2", "text": "R$ 100.000 - R$ 500.000", "points": 5},
      {"id": "1-3", "text": "R$ 500.000 - R$ 1.000.000", "points": 10},
      {"id": "1-4", "text": "Acima de R$ 1.000.000", "points": 15}
    ]
  }]'::jsonb
),
(
  'Criativo Colorido',
  'Design vibrante e criativo com gradientes',
  true,
  '{
    "colors": {
      "primary": "hsl(280, 100%, 70%)",
      "secondary": "hsl(340, 100%, 85%)",
      "background": "hsl(270, 100%, 97%)",
      "text": "hsl(280, 50%, 20%)"
    },
    "typography": {
      "fontFamily": "Poppins",
      "titleSize": "4xl",
      "textSize": "lg"
    },
    "spacing": "spacious"
  }'::jsonb,
  '[]'::jsonb
),
(
  'Minimalista Elegante',
  'Design simples e elegante em tons neutros',
  true,
  '{
    "colors": {
      "primary": "hsl(0, 0%, 20%)",
      "secondary": "hsl(0, 0%, 90%)",
      "background": "hsl(0, 0%, 98%)",
      "text": "hsl(0, 0%, 10%)"
    },
    "typography": {
      "fontFamily": "Playfair Display",
      "titleSize": "3xl",
      "textSize": "base"
    },
    "spacing": "compact"
  }'::jsonb,
  '[]'::jsonb
);
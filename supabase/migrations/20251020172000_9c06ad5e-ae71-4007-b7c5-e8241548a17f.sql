-- Remover política existente se existir e recriar
DROP POLICY IF EXISTS "Qualquer um pode deletar formulários" ON public.forms;

-- Adicionar política de DELETE para a tabela forms
CREATE POLICY "Qualquer um pode deletar formulários" 
ON public.forms 
FOR DELETE 
USING (true);
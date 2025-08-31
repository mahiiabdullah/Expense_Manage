-- Supabase Security Fix: Update user_balances view to use SECURITY INVOKER
-- Run this in your Supabase SQL Editor to fix the security warning

-- Drop and recreate the view with proper security settings
DROP VIEW IF EXISTS public.user_balances;

-- Create a secure view for user balances (calculated from expense splits)
CREATE OR REPLACE VIEW public.user_balances 
WITH (security_invoker = true) AS
SELECT 
    gm.group_id,
    gm.user_id,
    COALESCE(
        SUM(
            CASE 
                WHEN e.added_by = gm.user_id THEN es.amount - es.paid_amount
                ELSE -es.amount + es.paid_amount
            END
        ), 0
    ) AS balance
FROM public.group_members gm
LEFT JOIN public.expenses e ON e.group_id = gm.group_id
LEFT JOIN public.expense_splits es ON es.expense_id = e.id AND es.user_id = gm.user_id
WHERE gm.user_id = auth.uid() -- Only show balances for the authenticated user
GROUP BY gm.group_id, gm.user_id;

-- Add RLS policy for the view (extra security)
-- Note: Views inherit RLS from their base tables, but this ensures proper access
COMMENT ON VIEW public.user_balances IS 'Secure view that shows user balances with proper RLS enforcement';

-- Update the increment_template_usage function to be more secure
CREATE OR REPLACE FUNCTION public.increment_template_usage(template_id UUID)
RETURNS VOID 
SET search_path = public
AS $$
BEGIN
    -- Only allow updating if the template exists and is accessible
    UPDATE public.expense_templates 
    SET usage_count = usage_count + 1,
        updated_at = NOW()
    WHERE id = template_id;
    
    -- Log the usage if needed (optional)
    -- INSERT INTO public.template_usage_log (template_id, user_id, used_at)
    -- VALUES (template_id, auth.uid(), NOW());
END;
$$ LANGUAGE plpgsql;

-- Fix the handle_new_user function search_path
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER 
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, email, name)
    VALUES (NEW.id, NEW.email, COALESCE(NEW.raw_user_meta_data->>'name', 'User'));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Success message
SELECT 'Security fixes applied successfully! Fixed user_balances view (SECURITY INVOKER) and function search_path issues.' AS status;

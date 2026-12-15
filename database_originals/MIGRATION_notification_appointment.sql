-- Безопасное расширение существующей схемы Vector_of_Health.
-- Выполнять после резервного копирования БД. Существующие уведомления сохраняются;
-- для старых строк id_appointment останется NULL, т.к. исходный архив не хранит эту связь.
BEGIN;
ALTER TABLE public.notification
    ADD COLUMN IF NOT EXISTS id_appointment INTEGER;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'notification_id_appointment_fkey'
          AND conrelid = 'public.notification'::regclass
    ) THEN
        ALTER TABLE public.notification
            ADD CONSTRAINT notification_id_appointment_fkey
            FOREIGN KEY (id_appointment)
            REFERENCES public.appointment(id_appointment)
            ON DELETE SET NULL;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_notification_appointment
    ON public.notification (id_appointment);
COMMIT;

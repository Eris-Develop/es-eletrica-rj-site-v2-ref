'use client';

import { useEffect } from 'react';
import { usePathname } from 'next/navigation';
import { supabase, supabaseReady } from '@/lib/supabase';

function getVisitorId() {
  if (typeof window === 'undefined') return '';
  let id = localStorage.getItem('es_visitor_id');
  if (!id) {
    id = crypto.randomUUID();
    localStorage.setItem('es_visitor_id', id);
  }
  return id;
}

export default function AnalyticsTracker() {
  const pathname = usePathname();

  useEffect(() => {
    async function registrar() {
      if (!supabaseReady || !supabase) return;

      const { error } = await supabase.from('site_visits').insert({
        visitor_id: getVisitorId(),
        path: pathname || '/',
        url: window.location.href,
        referrer: document.referrer || '',
        user_agent: navigator.userAgent || '',
        online_until: new Date(Date.now() + 5 * 60 * 1000).toISOString(),
      });

      if (error) console.error('Erro ao registrar visita:', error);
    }

    function registrarComConsentimento() {
      if (localStorage.getItem('lgpd_ok') === 'sim') registrar();
    }

    registrarComConsentimento();
    window.addEventListener('lgpd-consent-accepted', registrarComConsentimento);
    return () => window.removeEventListener('lgpd-consent-accepted', registrarComConsentimento);
  }, [pathname]);

  return null;
}

'use client'

import { useMemo, useState } from 'react'
import { Activity, CheckCircle2, CircleAlert, Globe2, Plus, Search, ShieldCheck, Timer, Trash2, XCircle } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog'

interface Site { id: number; name: string; url: string; status: 'متصل' | 'متوقف' | 'تحذير'; uptime: string; response: string; lastCheck: string }

const initialSites: Site[] = [
  { id: 1, name: 'موقع الشركة الرئيسي', url: 'https://example.com', status: 'متصل', uptime: '99.98%', response: '184ms', lastCheck: 'منذ دقيقة' },
  { id: 2, name: 'المتجر الإلكتروني', url: 'https://store.example.com', status: 'متصل', uptime: '99.94%', response: '241ms', lastCheck: 'منذ دقيقتين' },
  { id: 3, name: 'بوابة العملاء', url: 'https://portal.example.com', status: 'تحذير', uptime: '98.72%', response: '890ms', lastCheck: 'منذ 5 دقائق' },
]

const statusIcon = { متصل: CheckCircle2, متوقف: XCircle, تحذير: CircleAlert }

export function MonitoringDashboard() {
  const [sites, setSites] = useState(initialSites)
  const [query, setQuery] = useState('')
  const [open, setOpen] = useState(false)
  const [newSite, setNewSite] = useState({ name: '', url: '' })
  const filteredSites = useMemo(() => sites.filter((site) => `${site.name} ${site.url}`.toLowerCase().includes(query.toLowerCase())), [sites, query])
  const connected = sites.filter((site) => site.status === 'متصل').length

  function addSite() {
    if (!newSite.name.trim() || !newSite.url.trim()) return
    setSites((current) => [...current, { id: Date.now(), name: newSite.name, url: newSite.url, status: 'متصل', uptime: '100%', response: '—', lastCheck: 'الآن' }])
    setNewSite({ name: '', url: '' })
    setOpen(false)
  }

  return (
    <main className="min-h-screen bg-background" dir="rtl">
      <header className="border-b bg-card/80 backdrop-blur">
        <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-4 sm:px-6 lg:px-8">
          <div className="flex items-center gap-3"><div className="flex size-10 items-center justify-center rounded-xl bg-primary text-primary-foreground"><Activity /></div><div><p className="font-bold tracking-tight">مراقب</p><p className="text-xs text-muted-foreground">لوحة مراقبة المواقع</p></div></div>
          <div className="flex items-center gap-3"><Badge variant="secondary" className="hidden gap-2 sm:flex"><span className="size-2 rounded-full bg-emerald-500" /> الخدمة تعمل بشكل طبيعي</Badge><Button variant="outline" size="sm"><ShieldCheck data-icon="inline-start" /> الأمان</Button></div>
        </div>
      </header>
      <div className="mx-auto flex max-w-7xl flex-col gap-8 px-4 py-8 sm:px-6 lg:px-8">
        <section className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end"><div><p className="mb-2 text-sm font-medium text-primary">نظرة عامة</p><h1 className="text-balance text-3xl font-bold tracking-tight sm:text-4xl">أهلاً بك في لوحة المراقبة</h1><p className="mt-2 text-muted-foreground">تابع حالة مواقعك وأدائها من مكان واحد.</p></div><Dialog open={open} onOpenChange={setOpen}><DialogTrigger asChild><Button><Plus data-icon="inline-start" /> إضافة موقع</Button></DialogTrigger><DialogContent><DialogHeader><DialogTitle>إضافة موقع جديد</DialogTitle></DialogHeader><div className="flex flex-col gap-4"><Input placeholder="اسم الموقع" value={newSite.name} onChange={(e) => setNewSite({ ...newSite, name: e.target.value })} /><Input placeholder="https://example.com" type="url" value={newSite.url} onChange={(e) => setNewSite({ ...newSite, url: e.target.value })} /><Button onClick={addSite}>إضافة للمراقبة</Button></div></DialogContent></Dialog></section>
        <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4"><Stat title="إجمالي المواقع" value={String(sites.length)} detail="مواقع قيد المراقبة" icon={Globe2} /><Stat title="متصلة الآن" value={String(connected)} detail="من أصل المواقع" icon={CheckCircle2} positive /><Stat title="متوسط الاستجابة" value="438ms" detail="خلال آخر 24 ساعة" icon={Timer} /><Stat title="نسبة التوفر" value="99.54%" detail="آخر 30 يوماً" icon={Activity} positive /></section>
        <Card><CardHeader className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between"><div><CardTitle>المواقع المضافة</CardTitle><p className="mt-1 text-sm text-muted-foreground">آخر حالة معروفة لكل موقع</p></div><div className="relative w-full sm:w-72"><Search className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground" /><Input className="pr-9" placeholder="ابحث عن موقع..." value={query} onChange={(e) => setQuery(e.target.value)} /></div></CardHeader><CardContent><div className="flex flex-col gap-3">{filteredSites.map((site) => { const Icon = statusIcon[site.status]; return <div key={site.id} className="flex flex-col gap-4 rounded-xl border p-4 transition-colors hover:bg-muted/40 sm:flex-row sm:items-center sm:justify-between"><div className="flex min-w-0 items-center gap-3"><div className="flex size-10 shrink-0 items-center justify-center rounded-lg bg-muted"><Globe2 className="text-primary" /></div><div className="min-w-0"><p className="truncate font-semibold">{site.name}</p><p className="truncate text-sm text-muted-foreground">{site.url}</p></div></div><div className="flex items-center justify-between gap-5 sm:justify-end"><div className="text-center"><p className="text-xs text-muted-foreground">التوفر</p><p className="font-semibold">{site.uptime}</p></div><div className="text-center"><p className="text-xs text-muted-foreground">الاستجابة</p><p className="font-semibold">{site.response}</p></div><Badge variant={site.status === 'متصل' ? 'default' : 'secondary'} className="gap-1.5"><Icon />{site.status}</Badge><Button variant="ghost" size="icon" onClick={() => setSites((current) => current.filter((item) => item.id !== site.id))} aria-label={`حذف ${site.name}`}><Trash2 /></Button></div></div> })}</div></CardContent></Card>
      </div>
    </main>
  )
}
function Stat({ title, value, detail, icon: Icon, positive }: { title: string; value: string; detail: string; icon: typeof Activity; positive?: boolean }) { return <Card><CardContent className="flex items-start justify-between p-5"><div><p className="text-sm text-muted-foreground">{title}</p><p className="mt-2 text-2xl font-bold">{value}</p><p className={positive ? 'mt-1 text-xs text-emerald-600' : 'mt-1 text-xs text-muted-foreground'}>{detail}</p></div><div className="rounded-lg bg-muted p-2.5"><Icon className="text-primary" /></div></CardContent></Card> }
export default MonitoringDashboard

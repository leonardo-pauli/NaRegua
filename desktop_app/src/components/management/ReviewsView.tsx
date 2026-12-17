import { useState } from "react";
import { PaperPlaneRight, Star } from "@phosphor-icons/react";
import { toast } from "sonner";
import { replyToBarberReview } from "@/services/barber-data.service";
import type { BarberProfile, BarberReview } from "@/types/barber";

interface ReviewsViewProps {
  profile: BarberProfile;
}

export function ReviewsView({ profile }: ReviewsViewProps) {
  const [replyingId, setReplyingId] = useState<string | null>(null);
  const [replyDraft, setReplyDraft] = useState("");
  const [saving, setSaving] = useState(false);

  const reviews = profile.reviews;
  const avg =
    reviews.length > 0
      ? reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length
      : profile.rating;
  const repliedCount = reviews.filter((r) => Boolean(r.barberReply)).length;

  function startReply(review: BarberReview) {
    setReplyingId(review.id);
    setReplyDraft(review.barberReply ?? "");
  }

  async function submitReply(reviewId: string) {
    setSaving(true);
    try {
      await replyToBarberReview({
        barberShopId: profile.id,
        reviewId,
        reply: replyDraft,
      });
      toast.success("Resposta publicada com sucesso!");
      setReplyingId(null);
      setReplyDraft("");
    } catch {
      toast.error("Não foi possível salvar a resposta.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="border-b border-line pb-5">
        <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
          Reputação
        </p>
        <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
          Avaliações dos Clientes
        </h1>
        <div className="mt-2 flex items-center gap-2.5">
          <span className="precision-rule" />
          <p className="text-xs text-ink-muted">
            Acompanhe sua reputação e responda diretamente aos comentários.
          </p>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left summary */}
        <div className="space-y-4 xl:col-span-4">
          <div className="overflow-hidden rounded-xl bg-brand-purple text-white">
            <div className="h-[3px] w-full bg-brand-orange" />
            <div className="p-6">
              <p className="text-[10.5px] font-bold uppercase tracking-[0.14em] text-white/60">
                Nota geral
              </p>
              <div className="mt-2 flex items-baseline gap-2.5">
                <p className="font-display text-4xl font-bold tracking-tight">
                  {avg > 0 ? avg.toFixed(1) : "—"}
                </p>
                {avg > 0 && (
                  <span className="text-sm font-medium text-white/60">
                    / 5,0
                  </span>
                )}
              </div>
              <div className="mt-3 flex items-center gap-1">
                {Array.from({ length: 5 }).map((_, i) => (
                  <Star
                    key={i}
                    size={16}
                    weight={i < Math.round(avg) ? "fill" : "regular"}
                    className="text-brand-orange-light"
                  />
                ))}
              </div>
              <p className="mt-3 border-t border-white/15 pt-3 text-xs text-white/75">
                {reviews.length}{" "}
                {reviews.length === 1
                  ? "avaliação recebida"
                  : "avaliações recebidas"}
              </p>
            </div>
          </div>

          <div className="rounded-xl border border-line bg-surface p-5">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <p className="font-display text-sm font-bold text-ink">
                Engajamento
              </p>
            </div>
            <div className="mt-3 flex items-center justify-between border-t border-line pt-3 text-xs">
              <span className="text-ink-muted">Respondidas</span>
              <strong className="font-display text-sm font-bold text-brand-orange">
                {repliedCount} de {reviews.length}
              </strong>
            </div>
            <p className="mt-2.5 text-xs leading-relaxed text-ink-subtle">
              Responder às avaliações aumenta a confiança dos novos clientes no
              aplicativo Na Régua.
            </p>
          </div>
        </div>

        {/* Right reviews list */}
        <div className="xl:col-span-8">
          {reviews.length === 0 ? (
            <div className="rounded-xl border border-dashed border-line bg-surface p-14 text-center">
              <p className="font-display text-base font-bold text-ink">
                Nenhuma avaliação recebida ainda
              </p>
              <p className="mt-1 text-xs text-ink-muted">
                Assim que os clientes avaliarem seus atendimentos no app, elas
                aparecerão aqui.
              </p>
            </div>
          ) : (
            <div className="divide-y divide-line rounded-xl border border-line bg-surface">
              {reviews.map((review) => (
                <article key={review.id} className="p-5">
                  <div className="flex items-center justify-between gap-2">
                    <p className="font-display text-sm font-bold text-ink">
                      {review.authorName}
                    </p>
                    <div className="flex items-center gap-0.5">
                      {Array.from({ length: 5 }).map((_, i) => (
                        <Star
                          key={i}
                          size={14}
                          weight={
                            i < Math.round(review.rating) ? "fill" : "regular"
                          }
                          className="text-brand-orange"
                        />
                      ))}
                    </div>
                  </div>

                  {review.comment && (
                    <p className="mt-2 text-sm leading-relaxed text-ink-muted">
                      {review.comment}
                    </p>
                  )}

                  {review.barberReply && replyingId !== review.id && (
                    <div className="mt-3 rounded-lg border-l-2 border-brand-orange bg-canvas px-4 py-2.5">
                      <p className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-brand-orange">
                        Sua resposta
                      </p>
                      <p className="mt-1 text-xs leading-relaxed text-ink-muted">
                        {review.barberReply}
                      </p>
                    </div>
                  )}

                  {replyingId === review.id ? (
                    <div className="mt-3 space-y-2.5">
                      <textarea
                        rows={2}
                        maxLength={280}
                        value={replyDraft}
                        onChange={(e) => setReplyDraft(e.target.value)}
                        placeholder="Escreva sua resposta ao cliente..."
                        className="w-full resize-none rounded-lg border border-line bg-canvas p-3 text-xs text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                      />
                      <div className="flex justify-end gap-2">
                        <button
                          type="button"
                          onClick={() => setReplyingId(null)}
                          className="h-8 rounded-lg border border-line px-3 text-xs font-semibold text-ink-muted transition-colors hover:text-ink"
                        >
                          Cancelar
                        </button>
                        <button
                          type="button"
                          disabled={saving}
                          onClick={() => submitReply(review.id)}
                          className="inline-flex h-8 items-center gap-1.5 rounded-lg bg-brand-orange px-3.5 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
                        >
                          <PaperPlaneRight size={13} weight="bold" />
                          Publicar
                        </button>
                      </div>
                    </div>
                  ) : (
                    <div className="mt-3 flex justify-end">
                      <button
                        type="button"
                        onClick={() => startReply(review)}
                        className="text-xs font-bold text-brand-orange hover:underline"
                      >
                        {review.barberReply ? "Editar resposta" : "Responder"}
                      </button>
                    </div>
                  )}
                </article>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

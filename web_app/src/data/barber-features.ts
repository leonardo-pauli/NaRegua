export type BarberFeatureIconKey =
  | "calendar"
  | "storefront"
  | "chart"
  | "users"
  | "scissors"
  | "megaphone";

export interface BarberFeatureItem {
  slug: string;
  shortTitle: string;
  previewLine: string;
  title: string;
  summary: string;
  icon: BarberFeatureIconKey;
  highlights: string[];
  practicalExample: string;
}

export interface ClientHighlightItem {
  title: string;
  description: string;
  icon: "map" | "clock" | "wallet" | "bell";
}

export const CLIENT_HIGHLIGHTS: ClientHighlightItem[] = [
  {
    title: "Encontre barbearias perto de você",
    description:
      "Veja barbearias abertas agora, fotos reais de cortes, avaliações de clientes e abra a rota no mapa com um toque.",
    icon: "map",
  },
  {
    title: "Agende sem fila e sem esperar resposta",
    description:
      "Escolha um ou mais serviços, selecione seu barbeiro preferido e marque direto na agenda livre em poucos segundos.",
    icon: "clock",
  },
  {
    title: "Pagamento direto no local",
    description:
      "Sem taxas escondidas e sem cadastrar cartão no aplicativo. Você agenda online e paga diretamente na barbearia.",
    icon: "wallet",
  },
  {
    title: "Lembretes e favoritos sempre à mão",
    description:
      "Receba aviso antes do horário marcado, salve suas barbearias favoritas e remarque ou cancele pelo app.",
    icon: "bell",
  },
];

export const BARBER_FEATURES: BarberFeatureItem[] = [
  {
    slug: "agenda-inteligente",
    shortTitle: "Agenda Inteligente",
    previewLine: "Zero conflito de horários, encaixe manual e controle de status.",
    title: "Agenda Inteligente sem conflito de horários",
    summary:
      "Receba agendamentos direto no celular sem perder tempo respondendo mensagens repetidas. O app bloqueia automaticamente horários ocupados e respeita a duração real de cada serviço.",
    icon: "calendar",
    highlights: [
      "Escolha entre agendamento direto (confirma na hora) ou confirmação manual",
      "Bloqueio automático de horários ocupados para evitar dois clientes no mesmo horário",
      "Encaixe manual rápido para clientes que chegarem no balcão ou chamarem no WhatsApp",
      "Acompanhamento de status (Pendente, Confirmado, Em atendimento, Concluído e No-show)",
    ],
    practicalExample:
      "Se um cliente agendar Corte + Barba de 1 hora às 14:00, os horários de 14:00 e 14:30 ficam travados automaticamente para o próximo cliente.",
  },
  {
    slug: "painel-ao-vivo",
    shortTitle: "Painel ao Vivo",
    previewLine: "Abertura automática pelo horário e visão do próximo da cadeira.",
    title: "Painel ao Vivo com abertura automática",
    summary:
      "Abra o app e veja imediatamente quem é o próximo cliente da cadeira, o resumo do dia e o status da sua barbearia em tempo real.",
    icon: "storefront",
    highlights: [
      "Abertura e fechamento automáticos de acordo com sua grade semanal de horários",
      "Botão rápido para abrir fora do horário ou fechar temporariamente quando precisar",
      "Card de destaque do Próximo da Cadeira com horário, nome e serviço",
      "Contadores do dia: pendentes, confirmados, em atendimento e concluídos",
    ],
    practicalExample:
      "Se sua barbearia abre às 09:00, às 08:50 ela aparece automaticamente como fechada — mas você pode abrir antes com um toque se chegar cedo.",
  },
  {
    slug: "financeiro-comissoes",
    shortTitle: "Financeiro e Comissões",
    previewLine: "Faturamento por período, ticket médio e repasse da equipe.",
    title: "Painel Financeiro e Comissões sem planilhas",
    summary:
      "Acompanhe o caixa da barbearia sem precisar anotar em caderno. Cada atendimento concluído entra automaticamente no relatório financeiro.",
    icon: "chart",
    highlights: [
      "Faturamento realizado e previsto com filtros de Hoje, 7 dias, Mês e Todos",
      "Gráfico visual de faturamento dos últimos 7 dias e cálculo de ticket médio",
      "Taxa de conclusão e extrato detalhado de todos os atendimentos finalizados",
      "Cálculo automático de comissão (%) por barbeiro e valor líquido da barbearia",
    ],
    practicalExample:
      "Trabalha com equipe de 3 barbeiros? O app calcula automaticamente quanto cada profissional tem a receber de comissão no período escolhido.",
  },
  {
    slug: "clientes-crm",
    shortTitle: "CRM de Clientes",
    previewLine: "Histórico de visitas, selo VIP e anotações de cada cliente.",
    title: "CRM de Clientes com histórico e selo VIP",
    summary:
      "Conheça quem mais frequenta sua cadeira. O Na Régua monta automaticamente a ficha de cada cliente com histórico completo de serviços.",
    icon: "users",
    highlights: [
      "Lista completa de clientes com busca por nome, telefone ou anotação",
      "Ordenação por mais recentes, mais visitas ou maior valor gasto",
      "Selo VIP automático para clientes recorrentes da sua barbearia",
      "Anotações internas privadas por cliente (ex.: máquina usada, preferência de degradê) e atalho pro WhatsApp",
    ],
    practicalExample:
      "Antes do cliente sentar na cadeira, você consulta a anotação interna e já lembra exatamente o estilo de corte que ele gosta.",
  },
  {
    slug: "servicos-portfolio-equipe",
    shortTitle: "Serviços, Portfólio e Equipe",
    previewLine: "Catálogo com fotos, galeria de cortes e modo autônomo ou equipe.",
    title: "Catálogo de Serviços, Portfólio e Equipe",
    summary:
      "Monte uma vitrine profissional da sua barbearia em minutos, com preços, duração, fotos dos seus melhores cortes e cadastro de profissionais.",
    icon: "scissors",
    highlights: [
      "Serviços prontos com imagem para começar rápido ou criação de serviços personalizados",
      "Galeria de Portfólio com até 6 fotos dos seus cortes direto no perfil da barbearia",
      "Modo Barbeiro Autônomo ou Com Equipe com comissão individual por profissional",
      "Cadastro de endereço facilitado com preenchimento automático pelo CEP",
    ],
    practicalExample:
      "Você começa trabalhando sozinho no modo Autônomo e, quando contratar outros barbeiros, ativa o modo Com Equipe em um toque.",
  },
  {
    slug: "folgas-regras-avaliacoes",
    shortTitle: "Folgas, Regras e Avaliações",
    previewLine: "Bloqueie folgas, responda avaliações e divulgue sua barbearia.",
    title: "Folgas, Política de Cancelamento, Avaliações e Divulgação",
    summary:
      "Tenha controle total sobre sua rotina, sua reputação e a forma como novos clientes chegam até a sua agenda.",
    icon: "megaphone",
    highlights: [
      "Cadastre folgas de dia inteiro ou faixas de horário pontuais sem alterar sua grade semanal",
      "Configure o prazo mínimo de antecedência para cancelamento ou remarcação pelo cliente",
      "Receba avaliações verificadas após os cortes e responda diretamente aos comentários",
      "Compartilhe sua barbearia no WhatsApp e Instagram com mensagem pronta",
    ],
    practicalExample:
      "Precisou resolver algo na quinta-feira das 14h às 16h? Basta lançar uma folga pontual que esses horários somem da agenda automaticamente.",
  },
];

import 'governance_screen.dart';
import 'bureau_screen.dart';
import 'widgets/invitations_panel.dart';
import '../../widgets/common/invite_member_dialog.dart';
import 'package:flutter/material.dart' hide Text;
import '../../../core/i18n/tonti_text.dart';
import '../../../core/theme/tonti_colors.dart';
import '../../../core/theme/tonti_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../data/mock_tonti_data.dart';
import '../../../models/tontine_model.dart';
import '../../../models/member_model.dart';
import '../../../models/transaction_model.dart';
import '../../../models/distribution_model.dart';
import '../../widgets/common/tonti_card.dart';
import '../../widgets/common/tonti_button.dart';
import '../../widgets/common/tonti_badge.dart';
import '../../../data/repositories/tontine_repository_impl.dart';
import '../../../data/datasources/local_tonti_datasource.dart';
import '../../../domain/entities/turn_entity.dart';
import '../../../core/network/api_client.dart';
import '../../../core/i18n/l10n.dart';

class TontineDetailScreen extends StatefulWidget {
  final TontineModel tontine;
  final VoidCallback onBack;
  final VoidCallback onRecordPayment;
  final String activeRole;

  const TontineDetailScreen({
    super.key,
    required this.tontine,
    required this.onBack,
    required this.onRecordPayment,
    required this.activeRole,
  });

  @override
  State<TontineDetailScreen> createState() => _TontineDetailScreenState();
}

class _TontineDetailScreenState extends State<TontineDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 28 : 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bouton retour & actions supérieures
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: widget.onBack,
                    icon: Icon(Icons.arrow_back, color: TontiColors.textPrimary),
                    label: Text(
                      tr('Retour à la liste des tontines'),
                      style: TextStyle(color: TontiColors.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      TontiButton(
                        label: tr('Vie de la tontine'),
                        icon: Icons.forum_outlined,
                        type: TontiButtonType.outline,
                        height: 38,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => GovernanceScreen(tontine: widget.tontine)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TontiButton(
                        label: tr('Gestion avancée'),
                        icon: Icons.tune,
                        type: TontiButtonType.outline,
                        height: 38,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => BureauScreen(tontine: widget.tontine)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TontiButton(
                        label: tr('Inviter un membre'),
                        icon: Icons.person_add_alt_1,
                        type: TontiButtonType.outline,
                        height: 38,
                        onPressed: () => _showInviteMemberModal(context),
                      ),
                      const SizedBox(width: 10),
                      TontiButton(
                        label: tr('Cotiser maintenant'),
                        icon: Icons.payments_outlined,
                        height: 38,
                        onPressed: widget.onRecordPayment,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Carte En-tête de la tontine
              _buildTontineHeaderCard(context, isDesktop),
              const SizedBox(height: 24),

              // Barre d'onglets
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: TontiColors.border, width: 1)),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: !isDesktop,
                  labelColor: TontiColors.primaryGold,
                  unselectedLabelColor: TontiColors.textSecondary,
                  indicatorColor: TontiColors.primaryGold,
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  tabs: [
                    Tab(icon: Icon(Icons.dashboard_outlined), text: tr('Vue d\'ensemble')),
                    Tab(icon: Icon(Icons.people_outline), text: tr('Membres & Rôles')),
                    Tab(icon: Icon(Icons.history), text: tr('Historique des Cotisations')),
                    Tab(icon: Icon(Icons.sync_alt), text: tr('Ordre de passage')),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Contenu de l'onglet actif
              SizedBox(
                // Hauteur proportionnelle à l'écran (bornée) plutôt que 600 px
                // fixes : le contenu défile à l'intérieur de l'onglet.
                height: (context.screenHeight * 0.75).clamp(420.0, 900.0),
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(isDesktop),
                    _buildMembersTab(isDesktop),
                    _buildCotisationsTab(isDesktop),
                    _buildDistributionsTab(isDesktop),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTontineHeaderCard(BuildContext context, bool isDesktop) {
    return TontiCard(
      padding: const EdgeInsets.all(24),
      hasGoldBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SplitRow(
  stackBelow: 500,
  start: AdaptiveRow(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [TontiColors.primaryGold, TontiColors.brandDarkGold],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.account_balance, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  ShrinkChild(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(spacing: 0, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Text(widget.tontine.name, style: TontiTypography.headingLarge),
                          const SizedBox(width: 10),
                          TontiBadge(label: widget.tontine.typeLabel, variant: BadgeVariant.gold),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(widget.tontine.description, style: TontiTypography.bodySmall),
                    ],
                  )),
                ],
              ),
  end: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(tr('Montant cagnotte par tour'), style: TextStyle(fontSize: 11, color: TontiColors.textSecondary)),
                  Text(
                    Formatters.formatFCFA(widget.tontine.totalCycleAmount),
                    style: TontiTypography.amountLarge.copyWith(color: TontiColors.primaryGold),
                  ),
                ],
              ),
),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          // Indicateurs rapides
          isDesktop
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildHeaderStat(tr('Cotisation par membre'), Formatters.formatFCFA(widget.tontine.contributionAmount)),
                    _buildHeaderStat(tr('Fréquence'), widget.tontine.frequencyLabel),
                    _buildHeaderStat(tr('Membres'), tr('{memberCount} membres', {'memberCount': widget.tontine.memberCount})),
                    _buildHeaderStat(tr('Prochaine levée'), tr('Dans {inDays} jours', {'inDays': widget.tontine.nextDueDate.difference(DateTime.now()).inDays})),
                    _buildHeaderStat(tr('Bénéficiaire en cours'), widget.tontine.safeBeneficiaryName),
                  ],
                )
              : Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    _buildHeaderStat(tr('Cotisation'), Formatters.formatFCFA(widget.tontine.contributionAmount)),
                    _buildHeaderStat(tr('Fréquence'), widget.tontine.frequencyLabel),
                    _buildHeaderStat(tr('Membres'), tr('{memberCount}', {'memberCount': widget.tontine.memberCount})),
                    _buildHeaderStat(tr('Prochaine levée'), tr('Dans {inDays}j', {'inDays': widget.tontine.nextDueDate.difference(DateTime.now()).inDays})),
                    _buildHeaderStat(tr('Bénéficiaire'), widget.tontine.safeBeneficiaryName),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: TontiColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: TontiColors.textPrimary)),
      ],
    );
  }

  // Onglet 1 : Vue d'ensemble
  Widget _buildOverviewTab(bool isDesktop) {
    return ListView(
      children: [
        TontiCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Règlement & Fonctionnement approuvé'), style: TontiTypography.headingMedium),
              const SizedBox(height: 10),
              Text(
                tr('1. Tout versement de cotisation doit être effectué au plus tard 48h avant la séance de distribution.\n2. Tout retard non justifié engendre une pénalité forfaitaire de 5 000 FCFA conformément à l\'article 12.\n3. Le déblocage des fonds de la cagnotte requiert obligatoirement la double signature du Trésorier et du Président.\n4. Les paiements en espèces sont reçus uniquement lors des séances physiques et font l\'objet d\'un reçu instantané.'),
                style: TextStyle(fontSize: 13, height: 1.6, color: TontiColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TontiCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('État de la collecte du cycle en cours'), style: TontiTypography.headingMedium),
              const SizedBox(height: 14),
              SplitRow(
  start: Text(
                    tr('Encaissé : {collectedAmountThisPeriod} / {totalCycleAmount}', {'collectedAmountThisPeriod': Formatters.formatFCFA(widget.tontine.collectedAmountThisPeriod), 'totalCycleAmount': Formatters.formatFCFA(widget.tontine.totalCycleAmount)}),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
  end: Text(
                    tr('{totalCycleAmount}% réuni', {'totalCycleAmount': ((widget.tontine.collectedAmountThisPeriod / widget.tontine.totalCycleAmount) * 100).toInt()}),
                    style: const TextStyle(color: TontiColors.primaryGold, fontWeight: FontWeight.w700),
                  ),
),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: widget.tontine.collectedAmountThisPeriod / widget.tontine.totalCycleAmount,
                  minHeight: 10,
                  backgroundColor: TontiColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(TontiColors.primaryGold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Onglet 2 : Membres & Rôles
  Widget _buildMembersTab(bool isDesktop) {
    final tontineMembers = widget.tontine.members;
    return ListView.builder(
      itemCount: tontineMembers.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return InvitationsPanel(
            tontineNumericId: int.tryParse(
              widget.tontine.id.replaceAll(RegExp(r'[^0-9]'), ''),
            ),
            canInvite: widget.activeRole == 'Président',
            onChanged: () => setState(() {}),
          );
        }
        final mem = tontineMembers[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TontiCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: TontiColors.goldSoft,
                  child: Text(
                    mem.avatarInitials,
                    style: TextStyle(color: TontiColors.darkGold, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(spacing: 0, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Text(mem.fullName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(width: 8),
                          TontiBadge(
                            label: mem.roleLabel,
                            variant: mem.role == MemberRole.president || mem.role == MemberRole.tresorier
                                ? BadgeVariant.gold
                                : BadgeVariant.neutral,
                            isSmall: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(Formatters.formatCameroonPhone(mem.phone), style: TontiTypography.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      tr('Total cotisé : {totalContributed}', {'totalContributed': Formatters.formatFCFA(mem.totalContributed)}),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    TontiBadge(
                      label: mem.isUpToDate ? tr('À jour') : tr('En retard ({latePaymentsCount})', {'latePaymentsCount': mem.latePaymentsCount}),
                      variant: mem.isUpToDate ? BadgeVariant.success : BadgeVariant.danger,
                      isSmall: true,
                    ),
                    if (!mem.canContribute) ...[
                      const SizedBox(height: 4),
                      TontiBadge(
                        label: tr('⚠️ Pénalités • {unpaidPenaltiesCount} en cours (S\'accumulent)', {'unpaidPenaltiesCount': mem.unpaidPenaltiesCount}),
                        variant: BadgeVariant.danger,
                        isSmall: true,
                      ),
                    ],
                  ],
                ),
                if (widget.activeRole == 'Président' && mem.role != MemberRole.president) ...[
                  const SizedBox(width: 10),
                  IconButton(
                    icon: Icon(Icons.manage_accounts, color: TontiColors.darkGold, size: 22),
                    tooltip: tr('Attribuer un rôle statutaire (Président)'),
                    onPressed: () => _showAssignRoleModal(context, mem),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAssignRoleModal(BuildContext context, MemberModel member) {
    MemberRole selectedRole = member.role;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
      scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.admin_panel_settings, color: TontiColors.primaryGold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(tr('Gérer les droits : {fullName}', {'fullName': member.fullName}),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Règle statutaire : Seul le Président a la prérogative d\'assigner ou de modifier les rôles au sein du bureau exécutif.'),
                style: TextStyle(fontSize: 12, color: TontiColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Text(tr('Sélectionner le rôle statutaire :'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              RadioListTile<MemberRole>(
                value: MemberRole.tresorier,
                groupValue: selectedRole,
                title: Text(tr('Trésorier')),
                subtitle: Text(tr('Gestion des fonds, encaissements, 2nde signature')),
                onChanged: (val) => setModalState(() => selectedRole = val!),
              ),
              RadioListTile<MemberRole>(
                value: MemberRole.secretaire,
                groupValue: selectedRole,
                title: Text(tr('Secrétaire')),
                subtitle: Text(tr('Comptes-rendus, présences & convocations')),
                onChanged: (val) => setModalState(() => selectedRole = val!),
              ),
              RadioListTile<MemberRole>(
                value: MemberRole.commissaire,
                groupValue: selectedRole,
                title: Text(tr('Commissaire aux comptes')),
                subtitle: Text(tr('Contrôle de conformité et audit de caisse')),
                onChanged: (val) => setModalState(() => selectedRole = val!),
              ),
              RadioListTile<MemberRole>(
                value: MemberRole.membre,
                groupValue: selectedRole,
                title: Text(tr('Membre Simple')),
                subtitle: Text(tr('Cotisant actif régulier')),
                onChanged: (val) => setModalState(() => selectedRole = val!),
              ),
            ],
          ),
          actions: [
            OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Annuler'))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: TontiColors.primaryGold),
              onPressed: () async {
                final repo = TontineRepositoryImpl();
                final currentUser = LocalTontiDataSource().currentUser;
                final updated = await repo.updateMemberRole(
                  tontineId: widget.tontine.id,
                  memberId: member.id,
                  newRole: selectedRole,
                  performedByUser: currentUser,
                  reason: tr('Nomination statutaire par le Président'),
                );
                if (!context.mounted) return;
                if (!updated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr('Le serveur a refusé la modification du rôle. Vérifiez vos droits et la connexion.'),
                      ),
                      backgroundColor: TontiColors.alertRed,
                    ),
                  );
                  return;
                }
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tr('Rôle mis à jour pour {fullName} avec succès !', {'fullName': member.fullName})),
                    backgroundColor: TontiColors.successGreen,
                  ),
                );
              },
              child: Text(tr('Confirmer l\'attribution'), style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // Onglet 3 : Historique Cotisations
  Widget _buildCotisationsTab(bool isDesktop) {
    final cotisations = MockTontiData.transactions
        .where((t) => t.type == TransactionType.cotisation)
        .toList();

    return ListView.builder(
      itemCount: cotisations.length,
      itemBuilder: (context, index) {
        final item = cotisations[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TontiCard(
            padding: const EdgeInsets.all(14),
            child: SplitRow(
  start: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.memberName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${item.paymentMethodLabel} • ${item.reference}', style: TontiTypography.bodySmall),
                  ],
                ),
  end: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Formatters.formatFCFA(item.amount), style: TontiTypography.amountSmall),
                    const SizedBox(height: 4),
                    TontiBadge(label: tr('Encaissé'), variant: BadgeVariant.success, isSmall: true),
                  ],
                ),
  stackBelow: 420,
),
          ),
        );
      },
    );
  }

  void _snack(ApiResponse r, String okMsg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(r.isOk ? (r.message ?? okMsg) : (r.message ?? tr('Refusé par le serveur.'))),
      backgroundColor: r.isOk ? TontiColors.successGreen : TontiColors.alertRed,
    ));
    if (r.isOk) setState(() {});
  }

  Future<void> _swapTurn(int cycleId, TurnEntity source, List<TurnEntity> all) async {
    int? target;
    final others = all.where((t) => t.rank != source.rank).toList();
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
      scrollable: true,
          title: Text(tr('Permuter le tour')),
          content: DropdownButtonFormField<int>(
            value: target,
            hint: Text(tr('Permuter avec…')),
            items: others
                .map((t) => DropdownMenuItem(value: t.rank, child: Text(t.memberName)))
                .toList(),
            onChanged: (v) => setLocal(() => target = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Annuler'))),
            ElevatedButton(
              onPressed: target == null ? null : () => Navigator.pop(ctx, target),
              child: Text(tr('Permuter')),
            ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    final r = await LocalTontiDataSource().swapTurns(cycleId, rankSource: source.rank, rankTarget: chosen);
    _snack(r, tr('Tours permutés.'));
  }

  Future<void> _regenerateTurns(int cycleId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
      scrollable: true,
        title: Text(tr('Tirage au sort')),
        content: Text(tr('Régénérer l\'ordre de passage du cycle par tirage au sort ?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Annuler'))),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Tirer au sort'))),
        ],
      ),
    );
    if (ok != true) return;
    final r = await LocalTontiDataSource().regenerateTurnOrder(cycleId, methode: 'TIRAGE_SORT');
    _snack(r, tr('Ordre de passage régénéré.'));
  }

  String _fmtDate(DateTime? d) =>
      d == null ? '—' : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // Onglet 4 : Ordre de passage (tours du cycle en cours, contrat §1.9)
  Widget _buildDistributionsTab(bool isDesktop) {
    final ds = LocalTontiDataSource();
    final tid = LocalTontiDataSource.numericId(widget.tontine.id);
    final cycleId = ds.cycleIdFor(tid) ?? 1;
    final turns = ds.turnsFor(tid);
    final canManage = (ds.currentUser.isPresident || ds.currentUser.isTreasurer);
    if (turns.isEmpty) {
      return Center(child: Text(tr('Aucun tour planifié pour le cycle en cours.')));
    }
    return ListView(
      children: [
        if (canManage)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _regenerateTurns(cycleId),
                icon: const Icon(Icons.shuffle, size: 16),
                label: Text(tr('Tirage au sort')),
              ),
            ),
          ),
        for (final turn in turns)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TontiCard(
              padding: const EdgeInsets.all(16),
              hasGoldBorder: turn.status == TurnStatus.preteADistribuer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: TontiColors.goldSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: TontiColors.primaryGold.withOpacity(0.4)),
                          ),
                          child: Text(
                            'Tour #${turn.rank}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: TontiColors.darkGold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(turn.memberName,
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  TontiBadge(
                                    label: turn.statusLabel,
                                    variant: turn.status == TurnStatus.confirmee || turn.status == TurnStatus.effectuee
                                        ? BadgeVariant.success
                                        : turn.status == TurnStatus.preteADistribuer
                                            ? BadgeVariant.gold
                                            : BadgeVariant.neutral,
                                    isSmall: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr('Date prévue : {plannedDate} • Collecté : {collectedAmount} / {plannedAmount}', {'plannedDate': _fmtDate(turn.plannedDate), 'collectedAmount': Formatters.formatFCFA(turn.collectedAmount), 'plannedAmount': Formatters.formatFCFA(turn.plannedAmount)}),
                                style: TontiTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canManage && !turn.isFinished)
                    IconButton(
                      icon: Icon(Icons.swap_vert, color: TontiColors.darkGold),
                      tooltip: tr('Permuter ce tour'),
                      onPressed: () => _swapTurn(cycleId, turn, turns),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _showInviteMemberModal(BuildContext context) {
    final numericId = LocalTontiDataSource.numericId(widget.tontine.id) ?? 1;
    InviteMemberDialog.show(context, tontineId: numericId, onInviteSuccess: () {
      setState(() {});
    });
  }
}

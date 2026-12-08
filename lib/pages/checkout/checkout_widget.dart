import '/backend/api_requests/api_calls.dart';
import '/components/checkout_presentation.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'checkout_model.dart';
export 'checkout_model.dart';

class CheckoutWidget extends StatefulWidget {
  const CheckoutWidget({
    super.key,
    required this.idcobranca,
  });

  final String? idcobranca;

  static String routeName = 'Checkout';
  static String routePath = '/checkout';

  @override
  State<CheckoutWidget> createState() => _CheckoutWidgetState();
}

class _CheckoutWidgetState extends State<CheckoutWidget> {
  late CheckoutModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  late final Future<List<CobrancasRow>> _checkoutData;

  Future<List<CobrancasRow>> _loadCheckoutData() async {
    final userId = SupaFlow.client.auth.currentUser?.id;
    if (userId == null || widget.idcobranca == null) {
      throw const FormatException('Entre na sua conta para pagar.');
    }
    final rows = await CobrancasTable().querySingleRow(
      queryFn: (q) => q.eq('id', widget.idcobranca!).eq('user_id', userId),
    );
    if (rows.isEmpty || rows.first.tipoCobranca != 'aluno') {
      throw const FormatException('Cobrança indisponível para esta conta.');
    }
    final invoice = rows.first;
    final users = await UsersTable().querySingleRow(queryFn: (q) => q.eq('id', userId));
    if (users.isEmpty) throw const FormatException('Cadastro indisponível.');
    final buyer = users.first;
    final franchises = await FranquiasTable().querySingleRow(
      queryFn: (q) => q.eqOrNull('id', invoice.ifFranquia),
    );
    if (!mounted || SupaFlow.client.auth.currentUser?.id != userId) {
      throw const FormatException('Entre novamente para continuar.');
    }
    FFAppState().updatePagamentoCobrancaStruct((state) => state
      ..nome = buyer.nome
      ..email = buyer.email
      ..telefone = buyer.telefone
      ..cpfAluno = buyer.cpf
      ..cep = buyer.cep
      ..endereco = buyer.endereco
      ..bairro = buyer.bairro
      ..cidade = buyer.cidade
      ..numero = buyer.numero
      ..uf = buyer.uf
      ..plano = invoice.planoAluno
      ..idFranquiaIndicou = invoice.indicacao
      ..valor = invoice.valor
      ..valorParcelas = invoice.valorParcelas
      ..numParcelas = invoice.numParcelas
      ..walletFranquiaAluno = franchises.firstOrNull?.walletId
      ..status = invoice.statusCobranca
      ..idpagamentoAsaas = invoice.idCobrancaAsaas
      ..idClienteAsaas = ''
      ..validadePlano = buyer.ativoAte);
    return rows;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CheckoutModel());
    _checkoutData = _loadCheckoutData();

    _model.textController1 ??= TextEditingController(
        text: FFAppState().pagamentoCobranca.pixCopiaCola);
    _model.textFieldFocusNode ??= FocusNode();

    _model.txNomecartTextController ??= TextEditingController();
    _model.txNomecartFocusNode ??= FocusNode();

    _model.txNumcartTextController ??= TextEditingController();
    _model.txNumcartFocusNode ??= FocusNode();

    _model.txNumcartMask = MaskTextInputFormatter(mask: '#### #### #### ####');
    _model.txMesTextController ??= TextEditingController();
    _model.txMesFocusNode ??= FocusNode();

    _model.txMesMask = MaskTextInputFormatter(mask: '##');
    _model.txAnoTextController ??= TextEditingController();
    _model.txAnoFocusNode ??= FocusNode();

    _model.txAnoMask = MaskTextInputFormatter(mask: '####');
    _model.txCvvTextController ??= TextEditingController();
    _model.txCvvFocusNode ??= FocusNode();

    _model.txCvvMask = MaskTextInputFormatter(mask: '###');
    _model.txCpfTextController ??= TextEditingController();
    _model.txCpfFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  List<Widget> _erroPagamentoActions(BuildContext alertDialogContext) {
    return [
      TextButton(
        onPressed: () async {
          await launchUrl(Uri.parse('https://wa.me/5511912751899'));
        },
        child: Text('Chamar Suporte'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(alertDialogContext),
        child: Text('Ok'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => CheckoutEntrance(child: _checkoutBody(context));

  Widget _checkoutBody(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        body: SafeArea(
          top: true,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                flex: 6,
                child: Align(
                  alignment: AlignmentDirectional(0.0, 0.0),
                  child: Container(
                    width: MediaQuery.sizeOf(context).width * 1.0,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    alignment: AlignmentDirectional(0.0, 0.0),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Align(
                            alignment: AlignmentDirectional(0.0, -1.0),
                            child: FutureBuilder<List<CobrancasRow>>(
                              future: _checkoutData,
                              builder: (context, snapshot) {
                                // Customize what your widget looks like when it's loading.
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text('Erro ao carregar dados.',
                                        style: FlutterFlowTheme.of(context).bodyMedium),
                                  );
                                }
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: SizedBox(
                                      width: 50.0,
                                      height: 50.0,
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          FlutterFlowTheme.of(context).primary,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                List<CobrancasRow> containerCobrancasRowList =
                                    snapshot.data!;

                                final containerCobrancasRow =
                                    containerCobrancasRowList.isNotEmpty
                                        ? containerCobrancasRowList.first
                                        : null;

                                return Container(
                                  constraints: BoxConstraints(
                                    maxWidth: 520.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                  ),
                                  child: Align(
                                    alignment: AlignmentDirectional(0.0, 0.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        CheckoutHeader(
                                          installments: containerCobrancasRow?.numParcelas ?? 1,
                                          installmentAmount: containerCobrancasRow?.valorParcelas ?? 0,
                                          total: containerCobrancasRow?.valor ?? 0,
                                          onSelectCard: () {
                                            FFAppState().updatePagamentoCobrancaStruct((e) => e..visibilidadePagamento = 'Cartao');
                                            safeSetState(() {});
                                          },
                                        ),
                                        if (responsiveVisibility(
                                          context: context,
                                          phone: false,
                                          tablet: false,
                                          tabletLandscape: false,
                                          desktop: false,
                                        ))
                                          Material(
                                            color: Colors.transparent,
                                            elevation: 0.0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(22.0),
                                            ),
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                borderRadius:
                                                    BorderRadius.circular(22.0),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.all(20.0),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  children: [
                                                    FFButtonWidget(
                                                      onPressed: () async {
                                                        _model.getCliente =
                                                            await AsaasGroup
                                                                .gETClienteCall
                                                                .call(
                                                          email: FFAppState()
                                                              .pagamentoCobranca
                                                              .email,
                                                        );

                                                        if ((_model.getCliente
                                                                ?.succeeded ??
                                                            true)) {
                                                          if (AsaasGroup
                                                                  .gETClienteCall
                                                                  .contagem(
                                                                (_model.getCliente
                                                                        ?.jsonBody ??
                                                                    ''),
                                                              )! >=
                                                              1) {
                                                            FFAppState()
                                                                .updatePagamentoCobrancaStruct(
                                                              (e) => e
                                                                ..idClienteAsaas =
                                                                    AsaasGroup
                                                                        .gETClienteCall
                                                                        .id(
                                                                  (_model.getCliente
                                                                          ?.jsonBody ??
                                                                      ''),
                                                                ),
                                                            );
                                                            safeSetState(() {});
                                                          } else {
                                                            _model.criarCliente =
                                                                await AsaasGroup
                                                                    .criarClienteCall
                                                                    .call(
                                                              nome: FFAppState()
                                                                  .pagamentoCobranca
                                                                  .nome,
                                                              cpf: FFAppState()
                                                                  .pagamentoCobranca
                                                                  .cpfAluno,
                                                              email: FFAppState()
                                                                  .pagamentoCobranca
                                                                  .email,
                                                            );

                                                            if ((_model
                                                                    .criarCliente
                                                                    ?.succeeded ??
                                                                true)) {
                                                              FFAppState()
                                                                  .updatePagamentoCobrancaStruct(
                                                                (e) => e
                                                                  ..idClienteAsaas = AsaasGroup
                                                                      .criarClienteCall
                                                                      .idocliente(
                                                                        (_model.criarCliente?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                              );
                                                              safeSetState(
                                                                  () {});
                                                            } else {
                                                              await showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (alertDialogContext) {
                                                                  return AlertDialog(
                                                                    content: Text((_model
                                                                            .criarCliente
                                                                            ?.bodyText ??
                                                                        '')),
                                                                    actions:
                                                                        _erroPagamentoActions(
                                                                            alertDialogContext),
                                                                  );
                                                                },
                                                              );
                                                            }
                                                          }
                                                        } else {
                                                          await showDialog(
                                                            context: context,
                                                            builder:
                                                                (alertDialogContext) {
                                                              return AlertDialog(
                                                                content: Text((_model
                                                                        .getCliente
                                                                        ?.bodyText ??
                                                                    '')),
                                                                actions:
                                                                    _erroPagamentoActions(
                                                                        alertDialogContext),
                                                              );
                                                            },
                                                          );
                                                        }

                                                        if (containerCobrancasRow
                                                                    ?.indicacao !=
                                                                null &&
                                                            containerCobrancasRow
                                                                    ?.indicacao !=
                                                                '') {
                                                          _model.getWalletIndicacao =
                                                              await FranquiasTable()
                                                                  .queryRows(
                                                            queryFn: (q) =>
                                                                q.eqOrNull(
                                                              'id',
                                                              containerCobrancasRow
                                                                  ?.indicacao,
                                                            ),
                                                          );
                                                          _model.cobrancaPixComSplit =
                                                              await AsaasGroup
                                                                  .criarCobrancaPixComSplitCall
                                                                  .call(
                                                            idcobranca: widget!.idcobranca,
                                                            clienteid: FFAppState()
                                                                .pagamentoCobranca
                                                                .idClienteAsaas,
                                                            valortotal: FFAppState()
                                                                .pagamentoCobranca
                                                                .valor,
                                                            datacobranca:
                                                                dateTimeFormat(
                                                              "yyyy-MM-dd",
                                                              getCurrentTimestamp,
                                                              locale: FFLocalizations
                                                                      .of(context)
                                                                  .languageCode,
                                                            ),
                                                            descricao:
                                                                'Plano Aluno',
                                                            walletsplit: _model
                                                                .getWalletIndicacao
                                                                ?.firstOrNull
                                                                ?.walletId,
                                                            walletfranquiaAluno:
                                                                FFAppState()
                                                                    .pagamentoCobranca
                                                                    .walletFranquiaAluno,
                                                          );

                                                          if ((_model
                                                                  .cobrancaPixComSplit
                                                                  ?.succeeded ??
                                                              true)) {
                                                            _model.getQrCode =
                                                                await AsaasGroup
                                                                    .gETQRCodeCall
                                                                    .call(
                                                              id: AsaasGroup
                                                                  .criarCobrancaPixComSplitCall
                                                                  .idpagamento(
                                                                    (_model.cobrancaPixComSplit
                                                                            ?.jsonBody ??
                                                                        ''),
                                                                  )
                                                                  .toString(),
                                                            );

                                                            if ((_model
                                                                    .getQrCode
                                                                    ?.succeeded ??
                                                                true)) {
                                                              FFAppState()
                                                                  .updatePagamentoCobrancaStruct(
                                                                (e) => e
                                                                  ..imagemQr = AsaasGroup
                                                                      .gETQRCodeCall
                                                                      .imagemQr(
                                                                        (_model.getQrCode?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString()
                                                                  ..pixCopiaCola = AsaasGroup
                                                                      .gETQRCodeCall
                                                                      .imagemQr(
                                                                        (_model.getQrCode?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString()
                                                                  ..idpagamentoAsaas = AsaasGroup
                                                                      .criarCobrancaPixComSplitCall
                                                                      .idpagamento(
                                                                        (_model.cobrancaPixComSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                              );
                                                              safeSetState(
                                                                  () {});
                                                            } else {
                                                              await showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (alertDialogContext) {
                                                                  return AlertDialog(
                                                                    content: Text((_model
                                                                            .getQrCode
                                                                            ?.bodyText ??
                                                                        '')),
                                                                    actions:
                                                                        _erroPagamentoActions(
                                                                            alertDialogContext),
                                                                  );
                                                                },
                                                              );
                                                            }
                                                          } else {
                                                            await showDialog(
                                                              context: context,
                                                              builder:
                                                                  (alertDialogContext) {
                                                                return AlertDialog(
                                                                  content: Text((_model
                                                                          .cobrancaPixComSplit
                                                                          ?.bodyText ??
                                                                      '')),
                                                                  actions:
                                                                      _erroPagamentoActions(
                                                                          alertDialogContext),
                                                                );
                                                              },
                                                            );
                                                          }
                                                        } else {
                                                          _model.cobrancaPixSemSplit =
                                                              await AsaasGroup
                                                                  .criarCobrancaPixSemSplitCall
                                                                  .call(
                                                            idcobranca: widget!.idcobranca,
                                                            clienteid: FFAppState()
                                                                .pagamentoCobranca
                                                                .idClienteAsaas,
                                                            valortotal: FFAppState()
                                                                .pagamentoCobranca
                                                                .valor,
                                                            datacobranca:
                                                                dateTimeFormat(
                                                              "yyyy-MM-dd",
                                                              getCurrentTimestamp,
                                                              locale: FFLocalizations
                                                                      .of(context)
                                                                  .languageCode,
                                                            ),
                                                            descricao:
                                                                'Plano Pago Aluno Sem Indicação',
                                                            walletfranquiaAluno:
                                                                FFAppState()
                                                                    .pagamentoCobranca
                                                                    .walletFranquiaAluno,
                                                          );

                                                          if ((_model
                                                                  .cobrancaPixSemSplit
                                                                  ?.succeeded ??
                                                              true)) {
                                                            _model.getQrCodeSemSplit =
                                                                await AsaasGroup
                                                                    .gETQRCodeCall
                                                                    .call(
                                                              id: AsaasGroup
                                                                  .criarCobrancaPixSemSplitCall
                                                                  .idpagamento(
                                                                    (_model.cobrancaPixSemSplit
                                                                            ?.jsonBody ??
                                                                        ''),
                                                                  )
                                                                  .toString(),
                                                            );

                                                            if ((_model
                                                                    .getQrCodeSemSplit
                                                                    ?.succeeded ??
                                                                true)) {
                                                              FFAppState()
                                                                  .updatePagamentoCobrancaStruct(
                                                                (e) => e
                                                                  ..imagemQr = AsaasGroup
                                                                      .gETQRCodeCall
                                                                      .imagemQr(
                                                                        (_model.getQrCodeSemSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString()
                                                                  ..pixCopiaCola = AsaasGroup
                                                                      .gETQRCodeCall
                                                                      .copiaecola(
                                                                        (_model.getQrCodeSemSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString()
                                                                  ..idpagamentoAsaas = AsaasGroup
                                                                      .criarCobrancaPixSemSplitCall
                                                                      .idpagamento(
                                                                        (_model.cobrancaPixSemSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                              );
                                                              safeSetState(
                                                                  () {});
                                                            } else {
                                                              await showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (alertDialogContext) {
                                                                  return AlertDialog(
                                                                    content: Text((_model
                                                                            .getQrCodeSemSplit
                                                                            ?.bodyText ??
                                                                        '')),
                                                                    actions:
                                                                        _erroPagamentoActions(
                                                                            alertDialogContext),
                                                                  );
                                                                },
                                                              );
                                                            }
                                                          }
                                                        }

                                                        safeSetState(() {});
                                                      },
                                                      text: 'Gerar QR Code',
                                                      options: FFButtonOptions(
                                                        width: double.infinity,
                                                        height: 40.0,
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(
                                                                    16.0,
                                                                    0.0,
                                                                    16.0,
                                                                    0.0),
                                                        iconPadding:
                                                            EdgeInsetsDirectional
                                                                .fromSTEB(
                                                                    0.0,
                                                                    0.0,
                                                                    0.0,
                                                                    0.0),
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primary,
                                                        textStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .override(
                                                                  font: GoogleFonts
                                                                      .interTight(
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleSmall
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .titleSmall
                                                                        .fontStyle,
                                                                  ),
                                                                  color: Colors
                                                                      .white,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleSmall
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleSmall
                                                                      .fontStyle,
                                                                ),
                                                        elevation: 0.0,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                    ),
                                                    if (FFAppState()
                                                                .pagamentoCobranca
                                                                .imagemQr !=
                                                            null &&
                                                        FFAppState()
                                                                .pagamentoCobranca
                                                                .imagemQr !=
                                                            '')
                                                      Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8.0),
                                                            child:
                                                                Image.network(
                                                              'data:Image/png;base64,${FFAppState().pagamentoCobranca.imagemQr}',
                                                              width: MediaQuery.sizeOf(
                                                                              context)
                                                                          .width <
                                                                      kBreakpointSmall
                                                                  ? MediaQuery.sizeOf(
                                                                              context)
                                                                          .width *
                                                                      0.6
                                                                  : 200.0,
                                                              height: MediaQuery.sizeOf(
                                                                              context)
                                                                          .width <
                                                                      kBreakpointSmall
                                                                  ? MediaQuery.sizeOf(
                                                                              context)
                                                                          .width *
                                                                      0.6
                                                                  : 200.0,
                                                              fit: BoxFit.cover,
                                                            ),
                                                          ),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .max,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    Container(
                                                                  width: double
                                                                      .infinity,
                                                                  child:
                                                                      TextFormField(
                                                                    controller:
                                                                        _model
                                                                            .textController1,
                                                                    focusNode:
                                                                        _model
                                                                            .textFieldFocusNode,
                                                                    autofocus:
                                                                        false,
                                                                    enabled:
                                                                        true,
                                                                    readOnly:
                                                                        true,
                                                                    obscureText:
                                                                        false,
                                                                    decoration:
                                                                        InputDecoration(
                                                                      isDense:
                                                                          true,
                                                                      labelStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).labelMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                      hintText:
                                                                          'Código Pix',
                                                                      hintStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .override(
                                                                            font:
                                                                                GoogleFonts.inter(
                                                                              fontWeight: FlutterFlowTheme.of(context).labelMedium.fontWeight,
                                                                              fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                            ),
                                                                            letterSpacing:
                                                                                0.0,
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).labelMedium.fontStyle,
                                                                          ),
                                                                      enabledBorder:
                                                                          OutlineInputBorder(
                                                                        borderSide:
                                                                            BorderSide(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).alternate,
                                                                          width:
                                                                              1.0,
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(8.0),
                                                                      ),
                                                                      focusedBorder:
                                                                          OutlineInputBorder(
                                                                        borderSide:
                                                                            BorderSide(
                                                                          color:
                                                                              Color(0x00000000),
                                                                          width:
                                                                              1.0,
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(8.0),
                                                                      ),
                                                                      errorBorder:
                                                                          OutlineInputBorder(
                                                                        borderSide:
                                                                            BorderSide(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).error,
                                                                          width:
                                                                              1.0,
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(8.0),
                                                                      ),
                                                                      focusedErrorBorder:
                                                                          OutlineInputBorder(
                                                                        borderSide:
                                                                            BorderSide(
                                                                          color:
                                                                              FlutterFlowTheme.of(context).error,
                                                                          width:
                                                                              1.0,
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(8.0),
                                                                      ),
                                                                      filled:
                                                                          true,
                                                                      fillColor:
                                                                          FlutterFlowTheme.of(context)
                                                                              .primaryBackground,
                                                                    ),
                                                                    style: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .override(
                                                                          font:
                                                                              GoogleFonts.inter(
                                                                            fontWeight:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                            fontStyle:
                                                                                FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                          ),
                                                                          letterSpacing:
                                                                              0.0,
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .bodyMedium
                                                                              .fontStyle,
                                                                        ),
                                                                    cursorColor:
                                                                        FlutterFlowTheme.of(context)
                                                                            .primaryText,
                                                                    enableInteractiveSelection:
                                                                        true,
                                                                    validator: _model
                                                                        .textController1Validator
                                                                        .asValidator(
                                                                            context),
                                                                  ),
                                                                ),
                                                              ),
                                                              InkWell(
                                                                splashColor: Colors
                                                                    .transparent,
                                                                focusColor: Colors
                                                                    .transparent,
                                                                hoverColor: Colors
                                                                    .transparent,
                                                                highlightColor:
                                                                    Colors
                                                                        .transparent,
                                                                onTap:
                                                                    () async {
                                                                  await Clipboard.setData(ClipboardData(
                                                                      text: FFAppState()
                                                                          .pagamentoCobranca
                                                                          .pixCopiaCola));
                                                                },
                                                                child: Icon(
                                                                  Icons
                                                                      .content_copy,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryText,
                                                                  size: 24.0,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          FFButtonWidget(
                                                            onPressed:
                                                                () async {
                                                              _model.gETstatusPix =
                                                                  await AsaasGroup
                                                                      .gETStatusPixCall
                                                                      .call(
                                                                id: FFAppState()
                                                                    .pagamentoCobranca
                                                                    .idpagamentoAsaas,
                                                              );

                                                              if ((_model
                                                                      .gETstatusPix
                                                                      ?.succeeded ??
                                                                  true)) {
                                                                FFAppState()
                                                                    .updatePagamentoCobrancaStruct(
                                                                  (e) => e
                                                                    ..status = AsaasGroup
                                                                        .gETStatusPixCall
                                                                        .status(
                                                                          (_model.gETstatusPix?.jsonBody ??
                                                                              ''),
                                                                        )
                                                                        .toString(),
                                                                );
                                                                safeSetState(
                                                                    () {});
                                                                if ((FFAppState()
                                                                            .pagamentoCobranca
                                                                            .status ==
                                                                        'CONFIRMED') ||
                                                                    (FFAppState()
                                                                            .pagamentoCobranca
                                                                            .status ==
                                                                        'RECEIVED')) {
                                                                  await UsersTable()
                                                                      .update(
                                                                    data: {
                                                                      'ativo_ate': supaSerialize<DateTime>(FFAppState()
                                                                          .pagamentoCobranca
                                                                          .validadePlano),
                                                                    },
                                                                    matchingRows:
                                                                        (rows) =>
                                                                            rows.eqOrNull(
                                                                      'email',
                                                                      FFAppState()
                                                                          .pagamentoCobranca
                                                                          .email,
                                                                    ),
                                                                  );

                                                                  context.pushNamed(
                                                                      LoginWidget
                                                                          .routeName);
                                                                } else {
                                                                  await showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (alertDialogContext) {
                                                                      return AlertDialog(
                                                                        title: Text(
                                                                            'Revise os dados e tente novamente'),
                                                                        actions:
                                                                            _erroPagamentoActions(
                                                                                alertDialogContext),
                                                                      );
                                                                    },
                                                                  );
                                                                }
                                                              }

                                                              safeSetState(
                                                                  () {});
                                                            },
                                                            text:
                                                                'Já fiz o pagamento',
                                                            options:
                                                                FFButtonOptions(
                                                              width: double
                                                                  .infinity,
                                                              height: 40.0,
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          16.0,
                                                                          0.0,
                                                                          16.0,
                                                                          0.0),
                                                              iconPadding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0.0,
                                                                          0.0,
                                                                          0.0,
                                                                          0.0),
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primary,
                                                              textStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleSmall
                                                                      .override(
                                                                        font: GoogleFonts
                                                                            .interTight(
                                                                          fontWeight: FlutterFlowTheme.of(context)
                                                                              .titleSmall
                                                                              .fontWeight,
                                                                          fontStyle: FlutterFlowTheme.of(context)
                                                                              .titleSmall
                                                                              .fontStyle,
                                                                        ),
                                                                        color: Colors
                                                                            .white,
                                                                        letterSpacing:
                                                                            0.0,
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .titleSmall
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .titleSmall
                                                                            .fontStyle,
                                                                      ),
                                                              elevation: 0.0,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8.0),
                                                            ),
                                                          ),
                                                        ].divide(SizedBox(
                                                            height: 8.0)),
                                                      ),
                                                  ].divide(
                                                      SizedBox(height: 10.0)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        Material(
                                          color: Colors.transparent,
                                          elevation: 0.0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(22.0),
                                          ),
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              border: Border.all(color: const Color(0xFFE2E9E8)),
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryBackground,
                                              borderRadius:
                                                  BorderRadius.circular(22.0),
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.all(28.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.zero,
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12.0),
                                                        
                                                      ),
                                                      child: Padding(
                                                        padding: EdgeInsets.zero,
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .stretch,
                                                          children: [
                                                            Text(
                                                              'Dados do cartão',
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyMedium
                                                                  .override(
                                                                    font: GoogleFonts
                                                                        .inter(
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                                    fontSize:
                                                                        18.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontWeight,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .bodyMedium
                                                                        .fontStyle,
                                                                  ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0.0,
                                                                          8.0,
                                                                          0.0,
                                                                          0.0),
                                                              child: Text(
                                                                'Nome',
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                              ),
                                                            ),
                                                            Container(
                                                              width: double
                                                                  .infinity,
                                                              child:
                                                                  TextFormField(
                                                                controller: _model
                                                                    .txNomecartTextController,
                                                                focusNode: _model
                                                                    .txNomecartFocusNode,
                                                                autofocus: true,
                                                                autofillHints: [
                                                                  AutofillHints
                                                                      .email
                                                                ],
                                                                obscureText:
                                                                    false,
                                                                decoration: checkoutInputDecoration(context, 'Nome como está no cartão', Icons.person_outline_rounded),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                                cursorColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                validator: _model
                                                                    .txNomecartTextControllerValidator
                                                                    .asValidator(
                                                                        context),
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0.0,
                                                                          8.0,
                                                                          0.0,
                                                                          0.0),
                                                              child: Text(
                                                                'Número do Cartão',
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                              ),
                                                            ),
                                                            Container(
                                                              width: double
                                                                  .infinity,
                                                              child:
                                                                  TextFormField(
                                                                controller: _model
                                                                    .txNumcartTextController,
                                                                focusNode: _model
                                                                    .txNumcartFocusNode,
                                                                autofocus: true,
                                                                autofillHints: [
                                                                  AutofillHints
                                                                      .email
                                                                ],
                                                                obscureText:
                                                                    false,
                                                                decoration: checkoutInputDecoration(context, '0000 0000 0000 0000', Icons.credit_card_rounded),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                                cursorColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                validator: _model
                                                                    .txNumcartTextControllerValidator
                                                                    .asValidator(
                                                                        context),
                                                                inputFormatters: [
                                                                  _model
                                                                      .txNumcartMask
                                                                ],
                                                              ),
                                                            ),
                                                            Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .max,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Flexible(
                                                                  child:
                                                                      Container(
                                                                    width: MediaQuery.sizeOf(context)
                                                                            .width *
                                                                        0.3,
                                                                    decoration:
                                                                        BoxDecoration(),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Align(
                                                                          alignment: AlignmentDirectional(
                                                                              -1.0,
                                                                              0.0),
                                                                          child:
                                                                              Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0.0,
                                                                                8.0,
                                                                                0.0,
                                                                                0.0),
                                                                            child:
                                                                                Text(
                                                                              'Mês',
                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                    font: GoogleFonts.inter(
                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                    ),
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Container(
                                                                          width:
                                                                              double.infinity,
                                                                          child:
                                                                              TextFormField(
                                                                            controller:
                                                                                _model.txMesTextController,
                                                                            focusNode:
                                                                                _model.txMesFocusNode,
                                                                            autofocus:
                                                                                true,
                                                                            autofillHints: [
                                                                              AutofillHints.email
                                                                            ],
                                                                            obscureText:
                                                                                false,
                                                                            decoration: checkoutInputDecoration(context, 'MM', Icons.event_outlined),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                            cursorColor:
                                                                                FlutterFlowTheme.of(context).primary,
                                                                            validator:
                                                                                _model.txMesTextControllerValidator.asValidator(context),
                                                                            inputFormatters: [
                                                                              _model.txMesMask
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                Flexible(
                                                                  child:
                                                                      Container(
                                                                    decoration:
                                                                        BoxDecoration(),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Align(
                                                                          alignment: AlignmentDirectional(
                                                                              -1.0,
                                                                              0.0),
                                                                          child:
                                                                              Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0.0,
                                                                                8.0,
                                                                                0.0,
                                                                                0.0),
                                                                            child:
                                                                                Text(
                                                                              'Ano',
                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                    font: GoogleFonts.inter(
                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                    ),
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Container(
                                                                          width:
                                                                              double.infinity,
                                                                          child:
                                                                              TextFormField(
                                                                            controller:
                                                                                _model.txAnoTextController,
                                                                            focusNode:
                                                                                _model.txAnoFocusNode,
                                                                            autofocus:
                                                                                true,
                                                                            autofillHints: [
                                                                              AutofillHints.email
                                                                            ],
                                                                            obscureText:
                                                                                false,
                                                                            decoration: checkoutInputDecoration(context, 'AAAA', Icons.event_outlined),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                            cursorColor:
                                                                                FlutterFlowTheme.of(context).primary,
                                                                            validator:
                                                                                _model.txAnoTextControllerValidator.asValidator(context),
                                                                            inputFormatters: [
                                                                              _model.txAnoMask
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                Flexible(
                                                                  child:
                                                                      Container(
                                                                    decoration:
                                                                        BoxDecoration(),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .max,
                                                                      children: [
                                                                        Align(
                                                                          alignment: AlignmentDirectional(
                                                                              -1.0,
                                                                              0.0),
                                                                          child:
                                                                              Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0.0,
                                                                                8.0,
                                                                                0.0,
                                                                                0.0),
                                                                            child:
                                                                                Text(
                                                                              'CVV',
                                                                              style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                    font: GoogleFonts.inter(
                                                                                      fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                      fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                    ),
                                                                                    letterSpacing: 0.0,
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Container(
                                                                          width:
                                                                              double.infinity,
                                                                          child:
                                                                              TextFormField(
                                                                            controller:
                                                                                _model.txCvvTextController,
                                                                            focusNode:
                                                                                _model.txCvvFocusNode,
                                                                            autofocus:
                                                                                true,
                                                                            obscureText:
                                                                                false,
                                                                            decoration: checkoutInputDecoration(context, 'CVV', Icons.lock_outline_rounded),
                                                                            style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                  font: GoogleFonts.inter(
                                                                                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                  ),
                                                                                  letterSpacing: 0.0,
                                                                                  fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                                                                                  fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                                                                                ),
                                                                            cursorColor:
                                                                                FlutterFlowTheme.of(context).primary,
                                                                            validator:
                                                                                _model.txCvvTextControllerValidator.asValidator(context),
                                                                            inputFormatters: [
                                                                              _model.txCvvMask
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ].divide(SizedBox(
                                                                  width: 12.0)),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .fromSTEB(
                                                                          0.0,
                                                                          8.0,
                                                                          0.0,
                                                                          0.0),
                                                              child: Text(
                                                                'CPF/CNPJ do titular',
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                              ),
                                                            ),
                                                            Container(
                                                              width: double
                                                                  .infinity,
                                                              child:
                                                                  TextFormField(
                                                                controller: _model
                                                                    .txCpfTextController,
                                                                focusNode: _model
                                                                    .txCpfFocusNode,
                                                                autofocus: true,
                                                                obscureText:
                                                                    false,
                                                                decoration: checkoutInputDecoration(context, 'Somente números', Icons.badge_outlined),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyMedium
                                                                    .override(
                                                                      font: GoogleFonts
                                                                          .inter(
                                                                        fontWeight: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontWeight,
                                                                        fontStyle: FlutterFlowTheme.of(context)
                                                                            .bodyMedium
                                                                            .fontStyle,
                                                                      ),
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontWeight,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMedium
                                                                          .fontStyle,
                                                                    ),
                                                                keyboardType:
                                                                    TextInputType
                                                                        .number,
                                                                cursorColor:
                                                                    FlutterFlowTheme.of(
                                                                            context)
                                                                        .primary,
                                                                validator: _model
                                                                    .txCpfTextControllerValidator
                                                                    .asValidator(
                                                                        context),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  FFButtonWidget(
                                                    onPressed: () async {
                                                      var _shouldSetState =
                                                          false;
                                                      _model.getClienteCartao =
                                                          await AsaasGroup
                                                              .gETClienteCall
                                                              .call(
                                                        email: FFAppState()
                                                            .pagamentoCobranca
                                                            .email,
                                                      );

                                                      _shouldSetState = true;
                                                      if ((_model
                                                              .getClienteCartao
                                                              ?.succeeded ??
                                                          true)) {
                                                        if (AsaasGroup
                                                                .gETClienteCall
                                                                .contagem(
                                                              (_model.getClienteCartao
                                                                      ?.jsonBody ??
                                                                  ''),
                                                            )! >=
                                                            1) {
                                                          FFAppState()
                                                              .updatePagamentoCobrancaStruct(
                                                            (e) => e
                                                              ..idClienteAsaas =
                                                                  AsaasGroup
                                                                      .gETClienteCall
                                                                      .id(
                                                                (_model.getClienteCartao
                                                                        ?.jsonBody ??
                                                                    ''),
                                                              ),
                                                          );
                                                          safeSetState(() {});
                                                        } else {
                                                          _model.criarClienteCartao =
                                                              await AsaasGroup
                                                                  .criarClienteCall
                                                                  .call(
                                                            nome: FFAppState()
                                                                .pagamentoCobranca
                                                                .nome,
                                                            cpf: FFAppState()
                                                                .pagamentoCobranca
                                                                .cpfAluno,
                                                            email: FFAppState()
                                                                .pagamentoCobranca
                                                                .email,
                                                          );

                                                          _shouldSetState =
                                                              true;
                                                          if ((_model
                                                                  .criarClienteCartao
                                                                  ?.succeeded ??
                                                              true)) {
                                                            FFAppState()
                                                                .updatePagamentoCobrancaStruct(
                                                              (e) => e
                                                                ..idClienteAsaas = AsaasGroup
                                                                    .criarClienteCall
                                                                    .idocliente(
                                                                      (_model.criarClienteCartao
                                                                              ?.jsonBody ??
                                                                          ''),
                                                                    )
                                                                    .toString(),
                                                            );
                                                            safeSetState(() {});
                                                          } else {
                                                            await showDialog(
                                                              context: context,
                                                              builder:
                                                                  (alertDialogContext) {
                                                                return AlertDialog(
                                                                  content: Text((_model
                                                                          .criarClienteCartao
                                                                          ?.bodyText ??
                                                                      '')),
                                                                  actions:
                                                                      _erroPagamentoActions(
                                                                          alertDialogContext),
                                                                );
                                                              },
                                                            );
                                                          }
                                                        }
                                                      } else {
                                                        await showDialog(
                                                          context: context,
                                                          builder:
                                                              (alertDialogContext) {
                                                            return AlertDialog(
                                                              content: Text((_model
                                                                      .getClienteCartao
                                                                      ?.bodyText ??
                                                                  '')),
                                                              actions:
                                                                  _erroPagamentoActions(
                                                                      alertDialogContext),
                                                            );
                                                          },
                                                        );
                                                        if (_shouldSetState)
                                                          safeSetState(() {});
                                                        return;
                                                      }

                                                      if (containerCobrancasRow
                                                                  ?.indicacao !=
                                                              null &&
                                                          containerCobrancasRow
                                                                  ?.indicacao !=
                                                              '') {
                                                        _model.getip =
                                                            await BuscarIPCall
                                                                .call();

                                                        _shouldSetState = true;
                                                        _model.getFranquiaComSplit =
                                                            await GetWalletIdCall
                                                                .call(
                                                          franquiaId:
                                                              containerCobrancasRow
                                                                  ?.ifFranquia,
                                                        );

                                                        _shouldSetState = true;
                                                        _model.getFranquiaIndicacao =
                                                            await GetWalletIdCall
                                                                .call(
                                                          franquiaId:
                                                              containerCobrancasRow
                                                                  ?.indicacao,
                                                        );

                                                        _shouldSetState = true;
                                                        _model.cobrancaCartaoComSplit =
                                                            await AsaasGroup
                                                                .criarCobrancaCartaoComSplitCall
                                                                .call(
                                                          idcobranca: widget!.idcobranca,
                                                          clienteid: FFAppState()
                                                              .pagamentoCobranca
                                                              .idClienteAsaas,
                                                          valortotal: FFAppState()
                                                              .pagamentoCobranca
                                                              .valor,
                                                          datacobranca: functions
                                                              .normalizacaoUTC(),
                                                          descricao:
                                                              'Plano Aluno Pago Cartão',
                                                          walletFranqueadoExecutor:
                                                              (_model.getFranquiaComSplit
                                                                          ?.jsonBody ??
                                                                      '')
                                                                  .toString(),
                                                          nomecartao: _model
                                                              .txNomecartTextController
                                                              .text,
                                                          numerocartao: _model
                                                              .txNumcartTextController
                                                              .text,
                                                          mesexpiracartao: _model
                                                              .txMesTextController
                                                              .text,
                                                          anoexpira: _model
                                                              .txAnoTextController
                                                              .text,
                                                          cvv: _model
                                                              .txCvvTextController
                                                              .text,
                                                          nome: FFAppState()
                                                              .pagamentoCobranca
                                                              .nome,
                                                          email: FFAppState()
                                                              .pagamentoCobranca
                                                              .email,
                                                          cpf: FFAppState()
                                                              .pagamentoCobranca
                                                              .cpfAluno,
                                                          telefone: FFAppState()
                                                              .pagamentoCobranca
                                                              .telefone,
                                                          cep: FFAppState()
                                                              .pagamentoCobranca
                                                              .cep,
                                                          endereco: FFAppState()
                                                              .pagamentoCobranca
                                                              .endereco,
                                                          numero: FFAppState()
                                                              .pagamentoCobranca
                                                              .numero,
                                                          bairro: FFAppState()
                                                              .pagamentoCobranca
                                                              .bairro,
                                                          parcelas: FFAppState()
                                                              .pagamentoCobranca
                                                              .numParcelas,
                                                          valorParcela: FFAppState()
                                                              .pagamentoCobranca
                                                              .valorParcelas,
                                                          walletFranquiaIndicador:
                                                              (_model.getFranquiaIndicacao
                                                                          ?.jsonBody ??
                                                                      '')
                                                                  .toString(),
                                                          ip: BuscarIPCall.ip(
                                                            (_model.getip
                                                                    ?.jsonBody ??
                                                                ''),
                                                          ).toString(),
                                                        );

                                                        _shouldSetState = true;
                                                        if ((_model
                                                                .cobrancaCartaoComSplit
                                                                ?.succeeded ??
                                                            true)) {
                                                          await CobrancasTable()
                                                              .update(
                                                            data: {
                                                              'id_cobranca_asaas':
                                                                  AsaasGroup
                                                                      .criarCobrancaCartaoComSplitCall
                                                                      .idpagamento(
                                                                        (_model.cobrancaCartaoComSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                              'status_cobranca':
                                                                  AsaasGroup
                                                                      .criarCobrancaCartaoComSplitCall
                                                                      .statuspix(
                                                                        (_model.cobrancaCartaoComSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                            },
                                                            matchingRows:
                                                                (rows) => rows
                                                                    .eqOrNull(
                                                              'id',
                                                              widget!
                                                                  .idcobranca,
                                                            ),
                                                          );
                                                          FFAppState()
                                                              .updatePagamentoCobrancaStruct(
                                                            (e) => e
                                                              ..status = AsaasGroup
                                                                  .criarCobrancaCartaoComSplitCall
                                                                  .statuspix(
                                                                    (_model.cobrancaCartaoComSplit
                                                                            ?.jsonBody ??
                                                                        ''),
                                                                  )
                                                                  .toString(),
                                                          );
                                                          safeSetState(() {});
                                                          if ((FFAppState()
                                                                      .pagamentoCobranca
                                                                      .status ==
                                                                  'RECEIVED') ||
                                                              (FFAppState()
                                                                      .pagamentoCobranca
                                                                      .status ==
                                                                  'CONFIRMED')) {
                                                            await UsersTable()
                                                                .update(
                                                              data: {
                                                                'ativo_ate': supaSerialize<
                                                                        DateTime>(
                                                                    FFAppState()
                                                                        .pagamentoCobranca
                                                                        .validadePlano),
                                                              },
                                                              matchingRows:
                                                                  (rows) => rows
                                                                      .eqOrNull(
                                                                'email',
                                                                FFAppState()
                                                                    .pagamentoCobranca
                                                                    .email,
                                                              ),
                                                            );

                                                            context.pushNamed(
                                                                LoginWidget
                                                                    .routeName);
                                                          }
                                                        } else {
                                                          await showDialog(
                                                            context: context,
                                                            builder:
                                                                (alertDialogContext) {
                                                              return AlertDialog(
                                                                content: Text((_model
                                                                        .cobrancaCartaoComSplit
                                                                        ?.bodyText ??
                                                                    '')),
                                                                actions:
                                                                    _erroPagamentoActions(
                                                                        alertDialogContext),
                                                              );
                                                            },
                                                          );
                                                        }
                                                      } else {
                                                        _model.getIPsemSplit =
                                                            await BuscarIPCall
                                                                .call();

                                                        _shouldSetState = true;
                                                        _model.getFranquiSemSplit =
                                                            await GetWalletIdCall
                                                                .call(
                                                          franquiaId:
                                                              containerCobrancasRow
                                                                  ?.ifFranquia,
                                                        );

                                                        _shouldSetState = true;
                                                        _model.cobrancaCartaoSemSplit =
                                                            await AsaasGroup
                                                                .criarCobrancaCartaoSemSplitCall
                                                                .call(
                                                          idcobranca: widget!.idcobranca,
                                                          clienteid: FFAppState()
                                                              .pagamentoCobranca
                                                              .idClienteAsaas,
                                                          valortotal: FFAppState()
                                                              .pagamentoCobranca
                                                              .valor,
                                                          datacobranca: functions
                                                              .normalizacaoUTC(),
                                                          descricao:
                                                              'Plano Pago Aluno Sem Indicação',
                                                          nomecartao: _model
                                                              .txNomecartTextController
                                                              .text,
                                                          numerocartao: _model
                                                              .txNumcartTextController
                                                              .text,
                                                          mesexpiracartao: _model
                                                              .txMesTextController
                                                              .text,
                                                          anoexpira: _model
                                                              .txAnoTextController
                                                              .text,
                                                          cvv: _model
                                                              .txCvvTextController
                                                              .text,
                                                          ip: BuscarIPCall.ip(
                                                            (_model.getIPsemSplit
                                                                    ?.jsonBody ??
                                                                ''),
                                                          ).toString(),
                                                          nome: FFAppState()
                                                              .pagamentoCobranca
                                                              .nome,
                                                          email: FFAppState()
                                                              .pagamentoCobranca
                                                              .email,
                                                          cpf: FFAppState()
                                                              .pagamentoCobranca
                                                              .cpfAluno,
                                                          telefone: FFAppState()
                                                              .pagamentoCobranca
                                                              .telefone,
                                                          cep: FFAppState()
                                                              .pagamentoCobranca
                                                              .cep,
                                                          endereco: FFAppState()
                                                              .pagamentoCobranca
                                                              .endereco,
                                                          numero: FFAppState()
                                                              .pagamentoCobranca
                                                              .numero,
                                                          bairro: FFAppState()
                                                              .pagamentoCobranca
                                                              .bairro,
                                                          parcelas: FFAppState()
                                                              .pagamentoCobranca
                                                              .numParcelas,
                                                          valorParcela: FFAppState()
                                                              .pagamentoCobranca
                                                              .valorParcelas,
                                                          walletfranquiaAluno:
                                                              (_model.getFranquiSemSplit
                                                                          ?.jsonBody ??
                                                                      '')
                                                                  .toString(),
                                                        );

                                                        _shouldSetState = true;
                                                        if ((_model
                                                                .cobrancaCartaoSemSplit
                                                                ?.succeeded ??
                                                            true)) {
                                                          await CobrancasTable()
                                                              .update(
                                                            data: {
                                                              'id_cobranca_asaas':
                                                                  AsaasGroup
                                                                      .criarCobrancaCartaoSemSplitCall
                                                                      .idpagamento(
                                                                        (_model.cobrancaCartaoSemSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                              'status_cobranca':
                                                                  AsaasGroup
                                                                      .criarCobrancaCartaoSemSplitCall
                                                                      .status(
                                                                        (_model.cobrancaCartaoSemSplit?.jsonBody ??
                                                                            ''),
                                                                      )
                                                                      .toString(),
                                                            },
                                                            matchingRows:
                                                                (rows) => rows
                                                                    .eqOrNull(
                                                              'id',
                                                              widget!
                                                                  .idcobranca,
                                                            ),
                                                          );
                                                          FFAppState()
                                                              .updatePagamentoCobrancaStruct(
                                                            (e) => e
                                                              ..status = AsaasGroup
                                                                  .criarCobrancaCartaoSemSplitCall
                                                                  .status(
                                                                    (_model.cobrancaCartaoSemSplit
                                                                            ?.jsonBody ??
                                                                        ''),
                                                                  )
                                                                  .toString(),
                                                          );
                                                          safeSetState(() {});
                                                          if ((FFAppState()
                                                                      .pagamentoCobranca
                                                                      .status ==
                                                                  'RECEIVED') ||
                                                              (FFAppState()
                                                                      .pagamentoCobranca
                                                                      .status ==
                                                                  'CONFIRMED')) {
                                                            await UsersTable()
                                                                .update(
                                                              data: {
                                                                'ativo_ate': supaSerialize<
                                                                        DateTime>(
                                                                    FFAppState()
                                                                        .pagamentoCobranca
                                                                        .validadePlano),
                                                              },
                                                              matchingRows:
                                                                  (rows) => rows
                                                                      .eqOrNull(
                                                                'email',
                                                                FFAppState()
                                                                    .pagamentoCobranca
                                                                    .email,
                                                              ),
                                                            );

                                                            context.pushNamed(
                                                                LoginWidget
                                                                    .routeName);
                                                          }
                                                        } else {
                                                          await showDialog(
                                                            context: context,
                                                            builder:
                                                                (alertDialogContext) {
                                                              return AlertDialog(
                                                                content: Text((_model
                                                                        .cobrancaCartaoSemSplit
                                                                        ?.bodyText ??
                                                                    '')),
                                                                actions:
                                                                    _erroPagamentoActions(
                                                                        alertDialogContext),
                                                              );
                                                            },
                                                          );
                                                        }
                                                      }

                                                      context.goNamed(
                                                          LoginWidget
                                                              .routeName);

                                                      if (_shouldSetState)
                                                        safeSetState(() {});
                                                    },
                                                    text: 'Confirmar pagamento',
                                                    icon: const Icon(Icons.lock_outline_rounded, size: 17),
                                                    options: FFButtonOptions(
                                                      width: double.infinity,
                                                      height: 52.0,
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  16.0,
                                                                  0.0,
                                                                  16.0,
                                                                  0.0),
                                                      iconPadding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  0.0,
                                                                  0.0,
                                                                  0.0,
                                                                  0.0),
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primary,
                                                      textStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .override(
                                                                font: GoogleFonts
                                                                    .interTight(
                                                                  fontWeight: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleSmall
                                                                      .fontWeight,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleSmall
                                                                      .fontStyle,
                                                                ),
                                                                color: Colors
                                                                    .white,
                                                                letterSpacing:
                                                                    0.0,
                                                                fontWeight: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .fontWeight,
                                                                fontStyle: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .fontStyle,
                                                              ),
                                                      elevation: 0.0,
                                                      borderRadius:
                                                          BorderRadius.circular(14.0),
                                                    ),
                                                  ),
                                                ].divide(
                                                    SizedBox(height: 10.0)),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                  0.0, 40.0, 0.0, 0.0),
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(),
                                          ),
                                        ),
                                      ].divide(SizedBox(height: 12.0)),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (responsiveVisibility(
                context: context,
                phone: false,
                tablet: false,
                tabletLandscape: false,
              ))
                Expanded(
                  flex: 8,
                  child: Container(
                    width: 100.0,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: Image.asset(
                          'assets/images/bannerlogin.png',
                        ).image,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

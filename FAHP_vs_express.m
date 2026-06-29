%% =========================================================
%  compare_FAHP_Buckley_vs_Express.m
%
%  PARTE 1
%
%  Comparação entre:
%
%     1) FAHP Buckley Tradicional
%     2) FAHP-Express
%
%  utilizando a planilha:
%
%           AHP_NOVO.xlsx
%
% =========================================================

clear
clc
close all

fprintf('\n');
fprintf('==============================================\n');
fprintf(' FAHP BUCKLEY x FAHP EXPRESS\n');
fprintf('==============================================\n\n');

%% =========================================================
% CONFIGURAÇÕES
%% =========================================================

filename = 'AHP_NOVO.xlsx';

nCriteria = 5;

criterios = { ...
    'Mission Impact'
    'Cost'
    'Technical Risk'
    'Schedule'
    'Verification Risk'
    };

%% =========================================================
% LEITURA DAS ABAS
%% =========================================================

[~,sheets] = xlsfinfo(filename);

% ajuste caso necessário
abas = sheets(1:end);

nExperts = length(abas);

fprintf('Arquivo              : %s\n',filename);
fprintf('Stakeholders         : %d\n',nExperts);
fprintf('Critérios            : %d\n\n',nCriteria);

%% =========================================================
% EXECUTA BUCKLEY TRADICIONAL
%% =========================================================

fprintf('Executando FAHP Buckley...\n');

tic

[wBuck_fuzzy,...
 wBuck_crisp,...
 infoBuck] = ...
    get_ws1_fuzzy_from_fahp(filename);

tempoBuckley = toc;

fprintf('Concluído.\n\n');

%% =========================================================
% EXECUTA EXPRESS
%% =========================================================

fprintf('Executando FAHP Express...\n');

tic

[wExp_fuzzy,...
 wExp_crisp,...
 infoExp] = ...
    get_ws1_fuzzy_from_fahp_express(filename);

tempoExpress = toc;

fprintf('Concluído.\n\n');

%% =========================================================
% PESOS DO GRUPO
%% =========================================================

disp('==============================================');
disp('PESOS DO GRUPO');
disp('==============================================');

T_group = table( ...
    criterios,...
    wBuck_crisp,...
    wExp_crisp,...
    'VariableNames',...
    {'Criterion','Buckley','Express'});

disp(T_group)

%% =========================================================
% DIFERENÇA ENTRE PESOS
%% =========================================================

deltaAbs = wExp_crisp - wBuck_crisp;

deltaPct = 100*deltaAbs./wBuck_crisp;

T_delta = table(...
    criterios,...
    deltaAbs,...
    deltaPct,...
    'VariableNames',...
    {'Criterion','Delta','DeltaPercent'});

disp(' ')
disp('Diferenças:')
disp(T_delta)

%% =========================================================
% RANKINGS
%% =========================================================

[~,ordBuck] = sort(wBuck_crisp,'descend');
[~,ordExp]  = sort(wExp_crisp,'descend');

rankBuck = zeros(nCriteria,1);
rankExp  = zeros(nCriteria,1);

for i=1:nCriteria

    rankBuck(ordBuck(i)) = i;
    rankExp(ordExp(i))   = i;

end

T_rank = table(...
    criterios,...
    rankBuck,...
    rankExp,...
    rankExp-rankBuck,...
    'VariableNames',...
    {'Criterion',...
     'RankBuckley',...
     'RankExpress',...
     'DeltaRank'});

disp(' ')
disp('Ranking:')
disp(T_rank)

%% =========================================================
% MATRIZES INDIVIDUAIS
%% =========================================================

BuckleyIndividual = infoBuck.w_crisp_individual;
ExpressIndividual = infoExp.w_crisp_individual;

BuckleyFuzzy = infoBuck.w_fuzzy_individual;
ExpressFuzzy = infoExp.w_fuzzy_individual;

%% =========================================================
% COMPARAÇÃO INDIVIDUAL
%% =========================================================

disp(' ')
disp('==============================================');
disp('COMPARAÇÃO DOS ESPECIALISTAS');
disp('==============================================');

ErroMedio = zeros(nExperts,1);
ErroMax   = zeros(nExperts,1);
RMSE      = zeros(nExperts,1);

for e = 1:nExperts

    erro = ExpressIndividual(:,e) - BuckleyIndividual(:,e);

    ErroMedio(e)=mean(abs(erro));

    ErroMax(e)=max(abs(erro));

    RMSE(e)=sqrt(mean(erro.^2));

end

T_ind = table(...
    abas',...
    ErroMedio,...
    ErroMax,...
    RMSE,...
    'VariableNames',...
    {'Stakeholder',...
     'MAE',...
     'MaxError',...
     'RMSE'});

disp(T_ind)

%% =========================================================
% MATRIZES DE COMPARAÇÃO DOS PESOS
%% =========================================================
size(BuckleyIndividual)
size(ExpressIndividual)
A = BuckleyIndividual';

PesoBuckley = array2table(A);
PesoBuckley.Properties.VariableNames = criterios;

PesoBuckley.Stakeholder = abas(:);

PesoBuckley = movevars(...
    PesoBuckley,...
    'Stakeholder',...
    'Before',1);

PesoBuckley.Stakeholder = abas(:);

PesoBuckley = movevars(...
    PesoBuckley,...
    'Stakeholder',...
    'Before',1);

A = ExpressIndividual';

PesoExpress = array2table(A);
PesoExpress.Properties.VariableNames = criterios;

PesoExpress.Stakeholder = abas(:);

PesoExpress = movevars(...
    PesoExpress,...
    'Stakeholder',...
    'Before',1);

PesoExpress.Stakeholder = abas';

PesoExpress = movevars(...
    PesoExpress,...
    'Stakeholder',...
    'Before',1);

%% =========================================================
% EXPORTAÇÃO PARCIAL
%% =========================================================

writetable(T_group,...
    '01_GroupWeights.xlsx');

writetable(T_delta,...
    '02_DeltaWeights.xlsx');

writetable(T_rank,...
    '03_RankingComparison.xlsx');

writetable(T_ind,...
    '04_IndividualErrors.xlsx');

writetable(PesoBuckley,...
    '05_BuckleyIndividualWeights.xlsx');

writetable(PesoExpress,...
    '06_ExpressIndividualWeights.xlsx');

%% =========================================================
% RESUMO
%% =========================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('RESUMO\n');
fprintf('==============================================\n');

fprintf('Tempo Buckley : %.4f s\n',tempoBuckley);
fprintf('Tempo Express : %.4f s\n',tempoExpress);

fprintf('\n');

fprintf('Arquivos exportados:\n');

fprintf('01_GroupWeights.xlsx\n');
fprintf('02_DeltaWeights.xlsx\n');
fprintf('03_RankingComparison.xlsx\n');
fprintf('04_IndividualErrors.xlsx\n');
fprintf('05_BuckleyIndividualWeights.xlsx\n');
fprintf('06_ExpressIndividualWeights.xlsx\n');

fprintf('\n');

disp('Parte 1 finalizada com sucesso.')

%% =========================================================
% Variáveis disponíveis para as próximas partes
%
% wBuck_fuzzy
% wBuck_crisp
%
% wExp_fuzzy
% wExp_crisp
%
% BuckleyIndividual
% ExpressIndividual
%
% BuckleyFuzzy
% ExpressFuzzy
%
% infoBuck
% infoExp
%
% T_group
% T_delta
% T_rank
% T_ind
%
% =========================================================

%% =========================================================
% PARTE 2A
% ANÁLISE ESTATÍSTICA
%% =========================================================

disp(' ')
disp('==============================================')
disp('ANÁLISE ESTATÍSTICA')
disp('==============================================')

%% =========================================================
% CORRELAÇÕES DOS PESOS DO GRUPO
%% =========================================================

[rPearson,pPearson] = corr(...
    wBuck_crisp,...
    wExp_crisp,...
    'Type','Pearson');

[rSpearman,pSpearman] = corr(...
    wBuck_crisp,...
    wExp_crisp,...
    'Type','Spearman');

[rKendall,pKendall] = corr(...
    wBuck_crisp,...
    wExp_crisp,...
    'Type','Kendall');

fprintf('\n');
fprintf('========== CORRELAÇÕES ==========\n');

fprintf('Pearson  = %.6f (p = %.6g)\n',rPearson,pPearson);
fprintf('Spearman = %.6f (p = %.6g)\n',rSpearman,pSpearman);
fprintf('Kendall  = %.6f (p = %.6g)\n',rKendall,pKendall);

%% =========================================================
% ERROS GLOBAIS
%% =========================================================

erro = wExp_crisp - wBuck_crisp;

MAE_global = mean(abs(erro));

RMSE_global = sqrt(mean(erro.^2));

Max_global = max(abs(erro));

Bias_global = mean(erro);

fprintf('\n');
fprintf('========== ERROS ==========\n');

fprintf('MAE        = %.8f\n',MAE_global);
fprintf('RMSE       = %.8f\n',RMSE_global);
fprintf('Erro Máx   = %.8f\n',Max_global);
fprintf('Bias       = %.8f\n',Bias_global);

%% =========================================================
% ERRO RELATIVO
%% =========================================================

ErroRelativo = abs(erro)./wBuck_crisp*100;

T_erroGlobal = table(...
    criterios,...
    wBuck_crisp,...
    wExp_crisp,...
    erro,...
    ErroRelativo,...
    'VariableNames',...
    {'Criterion',...
     'Buckley',...
     'Express',...
     'Difference',...
     'RelativeErrorPercent'});

disp(' ')
disp(T_erroGlobal)

%% =========================================================
% ERRO POR CRITÉRIO
%% =========================================================

MAE_criterio = zeros(nCriteria,1);
RMSE_criterio = zeros(nCriteria,1);
Max_criterio = zeros(nCriteria,1);
STD_criterio = zeros(nCriteria,1);

for c=1:nCriteria

    e = ExpressIndividual(c,:) - BuckleyIndividual(c,:);

    MAE_criterio(c) = mean(abs(e));

    RMSE_criterio(c) = sqrt(mean(e.^2));

    Max_criterio(c) = max(abs(e));

    STD_criterio(c) = std(e);

end

T_criterio = table(...
    criterios,...
    MAE_criterio,...
    RMSE_criterio,...
    Max_criterio,...
    STD_criterio,...
    'VariableNames',...
    {'Criterion',...
     'MAE',...
     'RMSE',...
     'MaxError',...
     'STD'});

disp(' ')
disp('Erro por critério')
disp(T_criterio)

%% =========================================================
% ERRO POR STAKEHOLDER
%% =========================================================

MAE_stk = zeros(nExperts,1);
RMSE_stk = zeros(nExperts,1);
MAX_stk = zeros(nExperts,1);
BIAS_stk = zeros(nExperts,1);

for s=1:nExperts

    e = ExpressIndividual(:,s) - BuckleyIndividual(:,s);

    MAE_stk(s) = mean(abs(e));

    RMSE_stk(s) = sqrt(mean(e.^2));

    MAX_stk(s) = max(abs(e));

    BIAS_stk(s) = mean(e);

end

T_stk_stats = table(...
    abas',...
    MAE_stk,...
    RMSE_stk,...
    MAX_stk,...
    BIAS_stk,...
    'VariableNames',...
    {'Stakeholder',...
     'MAE',...
     'RMSE',...
     'MaxError',...
     'Bias'});

disp(' ')
disp(T_stk_stats)

%% =========================================================
% ESTATÍSTICAS DESCRITIVAS
%% =========================================================

Resumo = table;

Resumo.MediaBuckley = mean(wBuck_crisp);
Resumo.MediaExpress = mean(wExp_crisp);

Resumo.STDBuckley = std(wBuck_crisp);
Resumo.STDExpress = std(wExp_crisp);

Resumo.MinBuckley = min(wBuck_crisp);
Resumo.MaxBuckley = max(wBuck_crisp);

Resumo.MinExpress = min(wExp_crisp);
Resumo.MaxExpress = max(wExp_crisp);

Resumo.MAE = MAE_global;
Resumo.RMSE = RMSE_global;

Resumo.Pearson = rPearson;
Resumo.Spearman = rSpearman;
Resumo.Kendall = rKendall;

disp(' ')
disp(Resumo)

%% =========================================================
% MATRIZ DE DIFERENÇAS INDIVIDUAIS
%% =========================================================

DiffIndividual = ExpressIndividual - BuckleyIndividual;

T_diff = array2table(...
    DiffIndividual',...
    'VariableNames',criterios);

T_diff.Stakeholder = abas';

T_diff = movevars(...
    T_diff,...
    'Stakeholder',...
    'Before',1);

%% =========================================================
% MATRIZ DE ERRO ABSOLUTO
%% =========================================================

AbsDiff = abs(DiffIndividual);

T_abs = array2table(...
    AbsDiff',...
    'VariableNames',criterios);

T_abs.Stakeholder = abas';

T_abs = movevars(...
    T_abs,...
    'Stakeholder',...
    'Before',1);

%% =========================================================
% DISTÂNCIA EUCLIDIANA
%% =========================================================

DistEuclid = zeros(nExperts,1);

for s=1:nExperts

    DistEuclid(s)=norm(...
        ExpressIndividual(:,s)-BuckleyIndividual(:,s));

end

T_dist = table(...
    abas',...
    DistEuclid,...
    'VariableNames',...
    {'Stakeholder','EuclideanDistance'});

disp(' ')
disp(T_dist)

%% =========================================================
% EXPORTAÇÃO
%% =========================================================

writetable(T_erroGlobal,...
    '07_GlobalErrors.xlsx');

writetable(T_criterio,...
    '08_CriterionStatistics.xlsx');

writetable(T_stk_stats,...
    '09_StakeholderStatistics.xlsx');

writetable(Resumo,...
    '10_GlobalSummary.xlsx');

writetable(T_diff,...
    '11_DifferenceMatrix.xlsx');

writetable(T_abs,...
    '12_AbsoluteDifferenceMatrix.xlsx');

writetable(T_dist,...
    '13_EuclideanDistance.xlsx');

fprintf('\n');
fprintf('Parte 2A concluída.\n');
fprintf('Arquivos exportados:\n');
fprintf('07_GlobalErrors.xlsx\n');
fprintf('08_CriterionStatistics.xlsx\n');
fprintf('09_StakeholderStatistics.xlsx\n');
fprintf('10_GlobalSummary.xlsx\n');
fprintf('11_DifferenceMatrix.xlsx\n');
fprintf('12_AbsoluteDifferenceMatrix.xlsx\n');
fprintf('13_EuclideanDistance.xlsx\n');

%% =========================================================
% PARTE 3
% COMPARAÇÃO DAS MATRIZES AHP
%% =========================================================

disp(' ')
disp('==============================================')
disp('COMPARAÇÃO DAS MATRIZES')
disp('==============================================')

MAE_matrix  = zeros(nExperts,1);
RMSE_matrix = zeros(nExperts,1);
MAX_matrix  = zeros(nExperts,1);

MatrizOriginal = cell(nExperts,1);
MatrizExpress  = cell(nExperts,1);

for s = 1:nExperts

    %% -----------------------------------------
    % MATRIZ ORIGINAL
    %% -----------------------------------------

    M = readmatrix(filename,...
        'Sheet',abas{s},...
        'Range','B4:F8');

    MatrizOriginal{s}=M;

    %% -----------------------------------------
    % MATRIZ RECONSTRUÍDA PELO EXPRESS
    %% -----------------------------------------

    w = ExpressIndividual(:,s);

    Mexp = zeros(nCriteria);

    for i=1:nCriteria

        for j=1:nCriteria

            Mexp(i,j)=w(j)/w(i);

        end

    end

    MatrizExpress{s}=Mexp;

    %% -----------------------------------------
    % ERROS
    %% -----------------------------------------

    E = Mexp-M;

    MAE_matrix(s)=mean(abs(E(:)));

    RMSE_matrix(s)=sqrt(mean(E(:).^2));

    MAX_matrix(s)=max(abs(E(:)));

end

%% =========================================================
% TABELA
%% =========================================================

T_matrix = table(...
    abas',...
    MAE_matrix,...
    RMSE_matrix,...
    MAX_matrix,...
    'VariableNames',...
    {'Stakeholder',...
     'MAE',...
     'RMSE',...
     'MaxError'});

disp(T_matrix)

%% =========================================================
% ESTATÍSTICAS GERAIS
%% =========================================================

fprintf('\n');

fprintf('=====================================\n');
fprintf('MATRIZES RECONSTRUÍDAS\n');
fprintf('=====================================\n');

fprintf('MAE médio   : %.6f\n',mean(MAE_matrix));

fprintf('RMSE médio  : %.6f\n',mean(RMSE_matrix));

fprintf('Erro máximo : %.6f\n',max(MAX_matrix));

fprintf('Desvio MAE  : %.6f\n',std(MAE_matrix));

ResumoMatriz = table;

ResumoMatriz.MediaMAE = mean(MAE_matrix);

ResumoMatriz.MediaRMSE = mean(RMSE_matrix);

ResumoMatriz.MaxErro = max(MAX_matrix);

ResumoMatriz.MinErro = min(MAE_matrix);

ResumoMatriz.StdErro = std(MAE_matrix);

disp(ResumoMatriz)

writetable(...
    T_matrix,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','MatrixComparison');

writetable(...
    ResumoMatriz,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','MatrixSummary');

%% =========================================================
% PARTE 4
% COMPARAÇÃO DOS PESOS FUZZY (TRAPÉZIOS)
%% =========================================================

disp(' ')
disp('==============================================')
disp('COMPARAÇÃO DOS PESOS FUZZY')
disp('==============================================')

%% ---------------------------------------------------------
% Tabela dos trapézios do grupo
%% ---------------------------------------------------------

Buck_a = wBuck_fuzzy(:,1);
Buck_b = wBuck_fuzzy(:,2);
Buck_c = wBuck_fuzzy(:,3);
Buck_d = wBuck_fuzzy(:,4);

Exp_a = wExp_fuzzy(:,1);
Exp_b = wExp_fuzzy(:,2);
Exp_c = wExp_fuzzy(:,3);
Exp_d = wExp_fuzzy(:,4);

T_fuzzy = table(...
    criterios,...
    Buck_a,Buck_b,Buck_c,Buck_d,...
    Exp_a,Exp_b,Exp_c,Exp_d,...
    'VariableNames',...
    {'Criterion',...
     'Buck_a','Buck_b','Buck_c','Buck_d',...
     'Exp_a','Exp_b','Exp_c','Exp_d'});

disp(T_fuzzy)

%% ---------------------------------------------------------
% Diferença dos trapézios
%% ---------------------------------------------------------

DeltaFuzzy = wExp_fuzzy - wBuck_fuzzy;

T_deltaFuzzy = table(...
    criterios,...
    DeltaFuzzy(:,1),...
    DeltaFuzzy(:,2),...
    DeltaFuzzy(:,3),...
    DeltaFuzzy(:,4),...
    'VariableNames',...
    {'Criterion',...
     'Delta_a',...
     'Delta_b',...
     'Delta_c',...
     'Delta_d'});

disp(' ')
disp('Diferença dos trapézios')
disp(T_deltaFuzzy)

%% ---------------------------------------------------------
% Métricas fuzzy por critério
%% ---------------------------------------------------------

MAE_fuzzy = zeros(nCriteria,1);
RMSE_fuzzy = zeros(nCriteria,1);
MAX_fuzzy = zeros(nCriteria,1);

for k=1:nCriteria

    e = DeltaFuzzy(k,:);

    MAE_fuzzy(k)=mean(abs(e));

    RMSE_fuzzy(k)=sqrt(mean(e.^2));

    MAX_fuzzy(k)=max(abs(e));

end

T_metricasFuzzy = table(...
    criterios,...
    MAE_fuzzy,...
    RMSE_fuzzy,...
    MAX_fuzzy,...
    'VariableNames',...
    {'Criterion',...
     'MAE',...
     'RMSE',...
     'MaxError'});

disp(' ')
disp('Métricas fuzzy')
disp(T_metricasFuzzy)

%% ---------------------------------------------------------
% Erro global fuzzy
%% ---------------------------------------------------------

erroFuzzy = DeltaFuzzy(:);

MAE_global_fuzzy = mean(abs(erroFuzzy));

RMSE_global_fuzzy = sqrt(mean(erroFuzzy.^2));

MAX_global_fuzzy = max(abs(erroFuzzy));

fprintf('\n');

fprintf('==============================\n');
fprintf('MÉTRICAS FUZZY GLOBAIS\n');
fprintf('==============================\n');

fprintf('MAE  = %.8f\n',MAE_global_fuzzy);
fprintf('RMSE = %.8f\n',RMSE_global_fuzzy);
fprintf('MAX  = %.8f\n',MAX_global_fuzzy);

%% ---------------------------------------------------------
% Distância Euclidiana entre trapézios
%% ---------------------------------------------------------

DistTrap = zeros(nCriteria,1);

for k=1:nCriteria

    DistTrap(k)=norm(...
        wBuck_fuzzy(k,:)-...
        wExp_fuzzy(k,:));

end

T_distTrap = table(...
    criterios,...
    DistTrap,...
    'VariableNames',...
    {'Criterion',...
     'EuclideanDistance'});

disp(' ')
disp('Distância entre trapézios')
disp(T_distTrap)

%% ---------------------------------------------------------
% Similaridade Cosseno
%% ---------------------------------------------------------

CosineSimilarity = zeros(nCriteria,1);

for k=1:nCriteria

    a = wBuck_fuzzy(k,:);
    b = wExp_fuzzy(k,:);

    CosineSimilarity(k)=dot(a,b)/(norm(a)*norm(b));

end

T_cos = table(...
    criterios,...
    CosineSimilarity,...
    'VariableNames',...
    {'Criterion',...
     'CosineSimilarity'});

disp(' ')
disp('Similaridade dos trapézios')
disp(T_cos)

%% ---------------------------------------------------------
% Comparação stakeholder por stakeholder
%% ---------------------------------------------------------

MAE_fuzzy_ind = zeros(nExperts,1);
RMSE_fuzzy_ind = zeros(nExperts,1);

for s=1:nExperts

    B = squeeze(BuckleyFuzzy(:,:,s));
    E = squeeze(ExpressFuzzy(:,:,s));

    dif = E-B;

    MAE_fuzzy_ind(s)=mean(abs(dif(:)));

    RMSE_fuzzy_ind(s)=sqrt(mean(dif(:).^2));

end

T_fuzzy_ind = table(...
    abas',...
    MAE_fuzzy_ind,...
    RMSE_fuzzy_ind,...
    'VariableNames',...
    {'Stakeholder',...
     'MAE',...
     'RMSE'});

disp(' ')
disp('Comparação fuzzy dos stakeholders')
disp(T_fuzzy_ind)

%% ---------------------------------------------------------
% Estatísticas
%% ---------------------------------------------------------

ResumoFuzzy = table;

ResumoFuzzy.MAE = MAE_global_fuzzy;
ResumoFuzzy.RMSE = RMSE_global_fuzzy;
ResumoFuzzy.MaxError = MAX_global_fuzzy;

ResumoFuzzy.MediaDistancia = mean(DistTrap);
ResumoFuzzy.MaxDistancia = max(DistTrap);

ResumoFuzzy.MediaCosine = mean(CosineSimilarity);

disp(' ')
disp(ResumoFuzzy)

%% ---------------------------------------------------------
% Exportação
%% ---------------------------------------------------------

writetable(T_fuzzy,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyWeights');

writetable(T_deltaFuzzy,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyDelta');

writetable(T_metricasFuzzy,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyMetrics');

writetable(T_distTrap,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyDistance');

writetable(T_cos,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyCosine');

writetable(T_fuzzy_ind,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzyIndividual');

writetable(ResumoFuzzy,...
    'Resultados_FAHP_Comparison.xlsx',...
    'Sheet','FuzzySummary');

fprintf('\n');
fprintf('Parte 4 concluída.\n');

%% =========================================================
% FIGURA 1
% PESOS FINAIS
%% =========================================================

figure;

bar([wBuck_crisp wExp_crisp])

grid on

xticks(1:nCriteria)

xticklabels(criterios)

ylabel('Weight')

legend('Buckley','Express',...
    'Location','best')

title('Final criteria weights')

saveas(gcf,'Fig01_FinalWeights.png')

figure

scatter(...
    wBuck_crisp,...
    wExp_crisp,...
    120,...
    'filled')

hold on

plot([0 max(wBuck_crisp)],...
     [0 max(wBuck_crisp)],...
     '--k')

grid on

xlabel('Buckley')

ylabel('Express')

title('Buckley versus Express')

saveas(gcf,'Fig02_ScatterWeights.png')

ErroMedio = zeros(nCriteria);

for s=1:nExperts

    E = abs(...
        MatrizExpress{s}...
        -...
        MatrizOriginal{s});

    ErroMedio = ErroMedio + E;

end

ErroMedio = ErroMedio/nExperts;

figure

imagesc(ErroMedio)

colorbar

xticks(1:nCriteria)

yticks(1:nCriteria)

xticklabels(criterios)

yticklabels(criterios)

title('Average reconstruction error')

saveas(gcf,'Fig03_Heatmap.png')

figure

boxplot(...
    [MAE_stk RMSE_stk])

grid on

xticklabels({'MAE','RMSE'})

ylabel('Error')

title('Individual errors')

saveas(gcf,'Fig04_Boxplot.png')

figure

polarplot(...
    [wBuck_crisp;wBuck_crisp(1)],...
    '-o')

hold on

polarplot(...
    [wExp_crisp;wExp_crisp(1)],...
    '-s')

legend('Buckley','Express')

title('Radar comparison')

saveas(gcf,'Fig05_Radar.png')

figure

bar(DistTrap)

grid on

xticks(1:nCriteria)

xticklabels(criterios)

ylabel('Euclidean distance')

title('Distance between fuzzy trapezoids')

saveas(gcf,'Fig06_FuzzyDistance.png')

figure

for k=1:nCriteria

    subplot(2,3,k)

    B = wBuck_fuzzy(k,:);
    E = wExp_fuzzy(k,:);

    xB = [B(1) B(2) B(3) B(4)];
    y  = [0 1 1 0];

    fill(xB,y,'b',...
        'FaceAlpha',0.35,...
        'EdgeColor','b');
    hold on

    xE = [E(1) E(2) E(3) E(4)];

    fill(xE,y,'r',...
        'FaceAlpha',0.35,...
        'EdgeColor','r');

    title(criterios{k})

    ylim([0 1.1])

    grid on

end

legend('Buckley','Express')
%% Largura do suporte

SupportBuck = wBuck_fuzzy(:,4) - wBuck_fuzzy(:,1);
SupportExp  = wExp_fuzzy(:,4) - wExp_fuzzy(:,1);

figure

bar([SupportBuck SupportExp])

grid on

xticks(1:nCriteria)
xticklabels(criterios)

ylabel('Support width (d-a)')

legend('Buckley','Express','Location','best')

title('Fuzzy uncertainty (support width)')

saveas(gcf,'Fig07_SupportWidth.png')

%% Área dos trapézios

AreaBuck = ((wBuck_fuzzy(:,4)-wBuck_fuzzy(:,1)) + ...
            (wBuck_fuzzy(:,3)-wBuck_fuzzy(:,2)))/2;

AreaExp = ((wExp_fuzzy(:,4)-wExp_fuzzy(:,1)) + ...
           (wExp_fuzzy(:,3)-wExp_fuzzy(:,2)))/2;

figure

bar([AreaBuck AreaExp])

grid on

xticks(1:nCriteria)
xticklabels(criterios)

ylabel('Area')

legend('Buckley','Express')

title('Area of fuzzy trapezoids')

saveas(gcf,'Fig08_TrapezoidArea.png')

DistTrap = zeros(nCriteria,1);

for k=1:nCriteria
    DistTrap(k)=norm(wBuck_fuzzy(k,:) - wExp_fuzzy(k,:));
end

figure

bar(DistTrap)

grid on

xticks(1:nCriteria)
xticklabels(criterios)

ylabel('Euclidean distance')

title('Distance between Buckley and Express trapezoids')

saveas(gcf,'Fig09_TrapezoidDistance.png')

SupportBuck = wBuck_fuzzy(:,4)-wBuck_fuzzy(:,1);
SupportExp  = wExp_fuzzy(:,4)-wExp_fuzzy(:,1);

CoreBuck = wBuck_fuzzy(:,3)-wBuck_fuzzy(:,2);
CoreExp  = wExp_fuzzy(:,3)-wExp_fuzzy(:,2);

AreaBuck = ((wBuck_fuzzy(:,4)-wBuck_fuzzy(:,1)) + ...
            (wBuck_fuzzy(:,3)-wBuck_fuzzy(:,2)))/2;

AreaExp = ((wExp_fuzzy(:,4)-wExp_fuzzy(:,1)) + ...
           (wExp_fuzzy(:,3)-wExp_fuzzy(:,2)))/2;

DistTrap = sqrt(sum((wBuck_fuzzy-wExp_fuzzy).^2,2));

T_uncertainty = table(...
    criterios,...
    SupportBuck,...
    SupportExp,...
    CoreBuck,...
    CoreExp,...
    AreaBuck,...
    AreaExp,...
    DistTrap,...
    'VariableNames',...
    {'Criterion',...
     'SupportBuck',...
     'SupportExpress',...
     'CoreBuck',...
     'CoreExpress',...
     'AreaBuck',...
     'AreaExpress',...
     'Distance'});

disp(T_uncertainty)

writetable(T_uncertainty,...
    '14_FuzzyUncertaintyComparison.xlsx');

%% =========================================================
% CRITERION-LEVEL PRESERVATION ANALYSIS
%% =========================================================

MeanRelDistance = zeros(nCriteria,1);
SDRelDistance   = zeros(nCriteria,1);
MaxRelDistance  = zeros(nCriteria,1);

MeanSupportPres = zeros(nCriteria,1);
MeanCorePres    = zeros(nCriteria,1);
MeanAreaPres    = zeros(nCriteria,1);

for c = 1:nCriteria

    RelDist = zeros(nExperts,1);

    SupportPres = zeros(nExperts,1);
    CorePres    = zeros(nExperts,1);
    AreaPres    = zeros(nExperts,1);

    for s = 1:nExperts

        B = squeeze(BuckleyFuzzy(c,:,s));
        E = squeeze(ExpressFuzzy(c,:,s));

        %% Relative Euclidean Distance (%)

        dist = norm(B-E);
        rel  = dist/norm(B);

        RelDist(s)=100*rel;

        %% Support

        SupportBuck = B(4)-B(1);
        SupportExp  = E(4)-E(1);

        SupportPres(s)=100*(1-abs(SupportBuck-SupportExp)/SupportBuck);

        %% Core

        CoreBuck = B(3)-B(2);
        CoreExp  = E(3)-E(2);

        CorePres(s)=100*(1-abs(CoreBuck-CoreExp)/CoreBuck);

        %% Area

        AreaBuck = (SupportBuck+CoreBuck)/2;
        AreaExp  = (SupportExp+CoreExp)/2;

        AreaPres(s)=100*(1-abs(AreaBuck-AreaExp)/AreaBuck);

    end

    % evita valores negativos (caso raro)

    SupportPres=max(SupportPres,0);
    CorePres=max(CorePres,0);
    AreaPres=max(AreaPres,0);

    MeanRelDistance(c)=mean(RelDist);
    SDRelDistance(c)=std(RelDist);
    MaxRelDistance(c)=max(RelDist);

    MeanSupportPres(c)=mean(SupportPres);
    MeanCorePres(c)=mean(CorePres);
    MeanAreaPres(c)=mean(AreaPres);

end

T_criterionValidation = table(...
    criterios,...
    MeanRelDistance,...
    SDRelDistance,...
    MaxRelDistance,...
    MeanSupportPres,...
    MeanCorePres,...
    MeanAreaPres,...
    'VariableNames',...
    {'Criterion',...
     'MeanRelativeDistance_pct',...
     'SD_pct',...
     'MaxRelativeDistance_pct',...
     'SupportPreservation_pct',...
     'CorePreservation_pct',...
     'AreaPreservation_pct'});

disp(T_criterionValidation)

writetable(T_criterionValidation,...
    '15_CriterionPreservation.xlsx');
function [bestCode,history,info] = ga_optimize_code(p,corrTable,links)
%GA_OPTIMIZE_CODE 论文图3.4、式(3-5)~(3-8)的排列遗传算法。
% 选择：轮盘赌；交叉：随机位置的元素交换；变异：非均匀变异离散化；
% 约束：任何时刻每个个体都必须是1:K的无重复排列。

rng(p.random.gaSeed,'twister');
N = p.ga.populationSize;
G = p.ga.maxGenerations;
K = p.K;

assert(p.ga.eliteCount>=1 && p.ga.eliteCount<N, ...
    'eliteCount必须位于[1,populationSize-1]。');

% 第一个个体固定为指定的优化前编码，其余个体随机生成。
population = zeros(N,K);
population(1,:) = p.codeInitial;
for i = 2:N
    population(i,:) = randperm(K);
end

initialCost = code_correlation_cost(p.codeInitial,corrTable,links);
bestCode = p.codeInitial;
bestCost = initialCost;

history.generation = (0:G).';
history.best = nan(G+1,1);
history.mean = nan(G+1,1);
history.best(1) = initialCost;
history.mean(1) = initialCost;

for g = 1:G
    costs = evaluate_population(population,corrTable,links);
    [generationBest,bestIndex] = min(costs);
    if generationBest < bestCost-p.ga.tolerance
        bestCost = generationBest;
        bestCode = population(bestIndex,:);
    end

    history.best(g+1) = bestCost;
    history.mean(g+1) = mean(costs);

    % 精英保留避免已获得的较优排列丢失。
    [~,order] = sort(costs,'ascend');
    newPopulation = population(order(1:p.ga.eliteCount),:);

    % 原问题是最小化；将代价转换为正适应度后按式(3-5)轮盘赌。
    fitness = 1./(costs+eps);
    while size(newPopulation,1) < N
        parent1 = population(roulette_select(fitness),:);
        parent2 = population(roulette_select(fitness),:);

        if rand < p.ga.crossoverRate
            [child1,child2] = element_exchange_crossover(parent1,parent2);
        else
            child1 = parent1;
            child2 = parent2;
        end

        if rand < p.ga.mutationRate
            child1 = nonuniform_permutation_mutation(child1,g,G);
        end
        if rand < p.ga.mutationRate
            child2 = nonuniform_permutation_mutation(child2,g,G);
        end

        assert(is_permutation(child1,K) && is_permutation(child2,K), ...
            '交叉或变异后出现重复/缺失编码。');

        newPopulation(end+1,:) = child1; %#ok<AGROW>
        if size(newPopulation,1) < N
            newPopulation(end+1,:) = child2; %#ok<AGROW>
        end
    end
    population = newPopulation;
end

info.initialCost = initialCost;
info.bestCost = bestCost;
info.generations = G;
info.paperReference = p.paperReference;
end

function costs = evaluate_population(population,corrTable,links)
costs = zeros(size(population,1),1);
for i = 1:size(population,1)
    costs(i) = code_correlation_cost(population(i,:),corrTable,links);
end
end

function index = roulette_select(fitness)
cdf = cumsum(fitness/sum(fitness));
index = find(rand<=cdf,1,'first');
if isempty(index)
    index = numel(fitness);
end
end

function [child1,child2] = element_exchange_crossover(parent1,parent2)
% 式(3-6)/(3-7)：在两个个体中随机选同一位置交换元素。
% 直接交换会破坏“编码不重复”约束，因此同步交换各自重复值所在位置。
K = numel(parent1);
j = randi(K);
a = parent1(j);
b = parent2(j);
child1 = parent1;
child2 = parent2;
if a~=b
    qb = find(child1==b,1,'first');
    qa = find(child2==a,1,'first');
    child1([j qb]) = child1([qb j]);
    child2([j qa]) = child2([qa j]);
end
end
%% 

function child = nonuniform_permutation_mutation(child,g,Gmax)
% 将式(3-8)的非均匀数值变异映射到排列空间：先按原式得到目标编码值，
% 再与该编码当前所在位置交换。既保留“前期步长大、后期步长小”的特点，
% 又严格满足ci~=cj。
K = numel(child);
j = randi(K);
a = child(j);
r2 = rand;
shrink = (1-g/Gmax)^2;
if rand>=0.5
    proposed = a+(K-a)*r2*shrink;
else
    proposed = a+(1-a)*r2*shrink;
end
newValue = min(K,max(1,round(proposed)));
q = find(child==newValue,1,'first');
child([j q]) = child([q j]);
end

function tf = is_permutation(x,K)
tf = isequal(sort(x),1:K);
end


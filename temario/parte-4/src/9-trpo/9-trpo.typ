#import "@preview/typslides:1.4.0": *

#show: typslides.with(
  ratio: "16-9",
  theme: "bluey",
)

#set text(lang: "es")
#set text(hyphenate: false)

#set figure(numbering: none)
#set document(date: none)

#let colmath(x, color: red) = text(fill: color)[$#x$]

#let blue = blue
#let green = green

// *****************************************************************************

#front-slide(
  title: "Aprendizaje por refuerzo",
  subtitle: "Trust Region Policy Optimization (TRPO)",
  authors: "Antonio Manjavacas",
)

// *****************************************************************************

#table-of-contents(title: "Contenidos")

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #framed[Los métodos basados en #stress[gradiente de la política] son capaces de aprender una política parametrizada $pi_bold(theta)$.]

  #cols[

  Una *política estocástica* define una distribución de probabilidad sobre las acciones $a$ dado un estado $s$. Esto es:

  #grayed[$ pi_bold(theta) (a|s) $]

  ][
    #image("images/politica_parametrizada.png")
  ]


]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #cols[

  Dada una acción $a_t$ en el estado $s_t$, definimos la #stress[función de ventaja] como:

  #grayed[$ hat(A)_pi (s_t,a_t) = q_pi (s_t, a_t) - v_pi (s_t) $]

  ][
    #image("images/funcion_ventaja.png")
  ]
  
  Es decir, describe cómo de bueno es tomar $a_t$ en $s_t$ en comparación con el valor esperado $v_pi (s_t)$.
]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #stress[VPG] (_Vanilla Policy Gradient_) es un algoritmo _on-policy_ que actualiza la política en la dirección del gradiente del rendimiento:

  #grayed[$
    nabla_bold(theta) J(pi_bold(theta)) = EE_(tau ~ pi_bold(theta)) [ sum_(t=0)^T nabla_bold(theta) ln pi_bold(theta) (a_t|s_t) hat(A)_pi_bold(theta) (s_t, a_t)]
  $]

  La actualización de $bold(theta)$ se realiza de la siguiente forma:

  #grayed[$ bold(theta) <- bold(theta) + alpha nabla_bold(theta) J(pi_bold(theta)) $]

]

// *****************************************************************************

#title-slide("Limitaciones de VPG")

// *****************************************************************************

#slide(title: [Limitaciones de VPG])[

  Limitaciones de #stress[VPG]:

  #framed[1. Si las actualizaciones de $bold(theta)$ son *demasiado pequeñas*, el aprendizaje puede ser muy lento.]

  #framed[2. Si las actualizaciones de $bold(theta)$ son *demasiado grandes*, pueden conducir a estados de los que el agente no puede recuperarse.]

]

// *****************************************************************************

#slide(title: [Limitaciones de VPG])[

  #cols[
    #image("images/vpg_mala_politica_sin_recuperacion.png")
  ][

    - Los datos empleados para entrenar dependen de la política actual.

    - Una mala actualización da lugar a una mala política, que da lugar a malos datos de entrenamiento, que a su vez dan lugar a una política aún peor, etc.

  ]

]

// *****************************************************************************

#slide(title: [Limitaciones de VPG])[

  #cols[

    #framed[3. *Cambios pequeños* en $bold(theta)$ no resultan necesariamente en cambios pequeños en $pi_bold(theta)$.]

    Limitar el tamaño de la actualización de $bold(theta)$ no garantiza que la política no cambie demasiado.

  ][

    #image("images/theta_vs_politica.png")
  ]

]

// *****************************************************************************

#title-slide("Trust Region Policy Optimization")

// *****************************************************************************

#slide(title:"TRPO")[

  #stress[Trust Region Policy Optimization] (TRPO) es un algoritmo propuesto por Schulman et al. (2015) que mejora el rendimiento de los métodos basados en gradiente de la política.

  - Basado en gradiente de la política, _on-policy_.

  - Optimización de políticas basada en *región de confianza*.

  *Idea principal*: en vez de limitar el tamaño de las actualizaciones de $bold(theta)$, limitamos el tamaño de los cambios en la política $pi_bold(theta)$.

  #framed[#emoji.books Schulman, John, et al. _Trust region policy optimization_. International Conference on Machine Learning. PMLR, 2015.]

]

// *****************************************************************************

#slide(title:"TRPO: ventajas")[

  Principales #stress[ventajas de TRPO]:

  #emoji.checkmark *Estabilidad*: evita que la política cambie demasiado en una sola actualización.

  #emoji.checkmark *Garantías teóricas*: en determinadas condiciones, mejora monótona en el rendimiento de la política (cada actualización da lugar a una política que es al menos tan buena como la anterior).

    - Menor dependencia de hiperparámetros.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  Para saber si una política mejora con respecto a otra, es necesario comparar sus rendimientos.

  #grayed[_¿Cómo medimos el rendimiento de una política?_]

  Y si queremos evitar que una política cambie demasiado con respecto a otra...

  #grayed[_¿Cómo podemos medir cuánto difieren dos políticas?_]

]

// *****************************************************************************

#title-slide("Rendimiento de una política")

// *****************************************************************************

#slide(title:"Rendimiento de una política")[

  El #stress[rendimiento] $J$ de una política $pi_bold(theta)$ se define como#footnote[En el artículo original de TRPO, se utiliza la notación $eta$ en lugar de $J$.]:

  #grayed[$ J (pi_bold(theta)) = EE_(tau ~ pi_bold(theta)) [sum^infinity_(t=0) gamma^t r(s_t)] $]
  
  Es decir: recompensa total descontada que se espera obtener siguiendo una trayectoria $tau$ según $pi_bold(theta)$.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  Podemos comparar dos políticas $pi_bold(theta)$ y $pi_bold(theta)'$ mediante la diferencia de sus rendimientos:

  #grayed[$ Delta_J = J(pi_bold(theta)') - J(pi_bold(theta)) $]

  - *Inconveniente*: es necesario obtener suficiente experiencia con las dos políticas. Esto puede ser demasiado costoso.

]

// *****************************************************************************

#slide(title:"Identidad de Kakade y Langford")[

  En lugar de calcular cada rendimiento por separado, podemos calcular solamente la diferencia, usando las ventajas de la política inicial.
  
  - Empleando la #stress[identidad de Kakade y Langford]:

  #grayed[$ J(pi_bold(theta)') - J(pi_bold(theta)) = sum_s rho_(pi_bold(theta)')(s) sum_a pi_bold(theta)' (a|s) hat(A)_pi_bold(theta) (s,a) $]

  Siendo: $ rho_(pi_bold(theta)') (s) = P(s_0 = s) + gamma P(s_1 = s) + gamma^2 P(s_2 = s) + ... $

  La expresión indica cuánto gana $pi_bold(theta)'$ respecto a $pi_bold(theta)$ en cada decisión, sumando todas las situaciones por las que pasa $pi_bold(theta)'$.
]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

#grayed[$ J(pi_bold(theta)') - J(pi_bold(theta)) = sum_s colmath(rho_pi_bold(theta)') (s) sum_a colmath(pi_bold(theta)') (a|s) hat(A)_pi_bold(theta) (s,a) $]

Nuestra ecuación responde a la pregunta: *"¿cómo sé si una política es mejor que otra sin tener que ejecutar la nueva política?"*.

La #stress[política candidata] $pi_bold(theta)'$ aparece en dos puntos de la ecuación:

- $colmath(pi_bold(theta)' (a|s))$: podemos calcularlo directamente evaluando la nueva política para un estado dado. No necesitamos ejecutar la política en el entorno.

- $colmath(rho_(pi_bold(theta)')(s))$: depende de cómo evoluciona el entorno cuando seguimos la nueva política. Para conocerla necesitamos, en general, interactuar con el entorno siguiendo $pi_bold(theta)'$ y observar qué estados visita. *Este es el problema*.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

Una alternativa es suponer que la política candidata $pi_bold(theta)'$ es *similar* a la política actual $pi_bold(theta)$, dando lugar a:

#grayed[
  $ J(pi_bold(theta)') - J(pi_bold(theta)) approx sum_s colmath(rho_pi_bold(theta), color: blue)(s) sum_a pi_bold(theta)' (a|s) hat(A)_pi_bold(theta) (s,a) $
]

*¿Por qué es razonable?* Si $pi_bold(theta)' (dot|s)$ es similar a $pi_bold(theta) (dot|s)$, entonces $rho_(pi_bold(theta)')(s) approx rho_(pi_bold(theta))(s)$ para todo estado $s$.

- Esta estimación es válida *si* $pi_bold(theta)'$ *no se aleja demasiado de* $pi_bold(theta)$.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

Tras el paso anterior, la mejora estimada es:

#grayed[
  $ Delta_eta approx sum_s rho_pi_bold(theta) (s) underbrace(sum_a pi_bold(theta)' (a|s) hat(A)_pi_bold(theta) (s,a), "Ganancia media de la nueva política")$
]
 
1. $sum_s rho_pi_bold(theta) (s)$ recorre los estados visitados por $pi_bold(theta)$. Es información de la que ya disponemos.

2. $sum_a pi_bold(theta)' (a|s) hat(A)_pi_bold(theta) (s,a)$ es la ventaja media que obtendría $pi_bold(theta)'$ en cada estado.

#framed[*Se evidencia otro problema*: como solamente contamos con los datos que provienen de $pi_bold(theta)$, no conocemos la ventaja de *todas* las acciones posibles en cada estado. Sólo de la que eligió $pi_bold(theta)$.]

]

// *****************************************************************************

#slide(title:"Muestreo por importancia")[

  La solución pasa por emplear #stress[muestreo por importancia] (_importance sampling_):

  $ (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) = "probabilidad con la nueva" / "probabilidad con la anterior" $

  - Si la nueva política favorece más la acción que la anterior, el ratio es mayor que 1.

  - Si la nueva política favorece menos la acción que la anterior, el ratio es menor que 1.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  El uso de _importance sampling_ nos lleva a reescribir la mejora estimada como#footnote[Se omite el factor $1/(1-gamma)$, no relevante al ser una aproximación.]:

  #grayed[$ J(pi_bold(theta)') - J(pi_bold(theta)) approx EE_(s,a ~ pi_bold(theta)) [ (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) hat(A)_pi_bold(theta) (s,a) ]$]

  ¿Cómo se usa en la práctica?

  1. *Una sola vez*: interactuar con el entorno siguiendo $pi_bold(theta)$ y registrar cada par $(s,a)$, estimando su ventaja, $hat(A)_pi_bold(theta) (s,a)$.

  2. *Para cada política nueva* $pi_bold(theta)'$: calcular el ratio $(pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s))$ utilizando los pares $(s,a)$ registrados en el paso 1 y multiplicarlo por $hat(A)_pi_bold(theta) (s,a)$.

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  #framed(title:"Conclusión")[Si una política nueva traslada probabilidad hacia las acciones con mayor ventaja (medida con la política anterior), la mejora estimada es positiva.]

  *¡IMPORTANTE!* Recordemos que esto solamente se cumple si la política nueva no se aleja demasiado de la anterior. 
  
  - Para medir cuánto difieren dos políticas, utilizamos la #stress[divergencia KL].

]

// *****************************************************************************

#title-slide("Divergencia KL")

// *****************************************************************************

#slide(title:"Divergencia KL")[

  La #stress[divergencia de Kullback-Leibler] (KL) es una medida de la similitud o diferencia entre dos distribuciones de probabilidad.

  - Sean $P$ y $Q$ dos distribuciones de probabilidad de una variable aleatoria discreta $x$, entonces:

  #grayed[$ D_"KL" (P||Q) = sum_x P(x) ln P(x) / Q(x) $]

  #text(size:15pt)[_Promedio, ponderado por $P$, de la diferencia logarítmica entre las probabilidades asignadas por $P$ y $Q$ a cada evento._]

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  #grayed[$ D_"KL" (P||Q) = sum_x P(x) ln P(x) / Q(x) $]

  - Requiere que $P$ y $Q$ sumen 1, y solamente es finita si $Q(x) > 0$ para todo $x$ tal que $P(x) > 0$.

  - Es *no simétrica*: en general, $D_"KL" (P||Q) != D_"KL" (Q||P)$.

  - Es *no negativa*: $D_"KL" (P||Q) >= 0$, y es *nula* si y sólo si $P = Q$.

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  Veamos en qué consiste paso a paso...

  - Si asignamos probabilidad $p$ a un evento, y dicho evento ocurre, su *"sorpresa"* se mide como

  #grayed[$ -ln p $]

  - Si $p=1$, la sorpresa es 0. Si $p$ es muy pequeña, la sorpresa es muy grande. 
  
  - Utilizamos $ln$ porque convierte los productos en sumas: las probabilidades de dos eventos independientes se multiplican, pero sus sorpresas se suman.

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  - Si los datos provienen de $P$ y usamos $P$ para predecir, la sorpresa media es la *entropía*:

  #grayed[$ H(P) = sum_x P(x) (-ln P(x)) $]

  - Si los datos vienen de $P$ (realidad) y usamos $Q$ para predecir, la sorpresa media es la *entropía cruzada*:

  #grayed[$ H(P,Q) = sum_x P(x) (-ln Q(x)) $]
]

// *****************************************************************************

#slide(title:"Divergencia KL")[

 Por tanto, la divergencia KL mide *cuánta sorpresa extra* obtenemos al usar $Q$ para predecir cuando los datos provienen de $P$:

  $ D_("KL")(P||Q) &= H(P,Q) - H(P) \
  &= sum_x P(x) (-ln Q(x) + ln P(x)) \
  &= sum_x P(x) ln P(x) / Q(x) $

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  #grayed[$ D_("KL")(P||Q) = sum_x P(x) ln P(x) / Q(x) $]

  - Si $P(x) = 0$, el término se toma como $0$ $->$ lo que nunca ocurre en la realidad no cuenta.

  - Si $Q(x) = 0$ pero $P(x) > 0$, el cociente se dispara a infinito y la divergencia KL es infinita $->$ $Q$ declaró imposible algo que sí pasa ("sorpresa infinita").

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  La *versión continua* de la divergencia KL se define tal que:

  #grayed[$ D_"KL" (P||Q) = integral_(-infinity)^infinity p(x) ln p(x)/q(x) dif x $]

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  Una forma compacta de expresar la divergencia KL es mediante la *esperanza*:

  #grayed[$ D_"KL" (P||Q) = EE_(x ~ P)[ln P(x) - ln Q(x)] $]

  - Si no podemos sumar todos los valores, tomamos muestras de $P$, calculamos las diferencias y promediamos.

]

// *****************************************************************************

#slide(title:"Demostración")[

  - Dado: $ D_"KL" (P||Q) = integral_(-infinity)^infinity p(x) ln p(x)/q(x) dif x $

  - Como: $EE_(x ~ P)[g(x)] = integral_(-infinity)^infinity p(x) g(x) dif x $

  - Si: $g(x) = ln (p(x)/q(x)) $

  - Entonces: $ D_"KL" (P||Q) = EE_(x ~ P)[ln (p(x)/q(x))] = EE_(x ~ P)[ln p(x) - ln q(x)] $
]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  Dado que las *políticas* definen distribuciones de probabilidad, podemos compararlas mediante la divergencia KL:

  #grayed[$ D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) = EE_(a ~ pi_bold(theta) (dot|s))[ln pi_bold(theta) (a|s) - ln pi_bold(theta)' (a|s)] $]
]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  #grayed[$ D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) = EE_(a ~ pi_bold(theta) (dot|s))[ln pi_bold(theta) (a|s) - ln pi_bold(theta)' (a|s)] $]

  - Tomando las acciones que la política anterior $pi_bold(theta)$ habría tomado, medimos la diferencia entre la probabilidad que asigna a esas acciones y la probabilidad que asigna la nueva política $pi_bold(theta)'$.

  - $pi_bold(theta)'$ puede cambiar sus preferencias, pero no puede considerar casi imposibles las acciones que $pi_bold(theta)$ tomaba con frecuencia.
]

// *****************************************************************************

#title-slide("Objetivo de TRPO")

// *****************************************************************************

#slide(title: "Objetivo de TRPO")[

  #framed(title:[*TRPO* emplea un objetivo sustituto (_surrogate objective_)])[
  - Se trata de una aproximación de la mejora de rendimiento.
  - Solo válida si la política candidata es cercana a la política actual.
  ]

  Se define tal que:

  #grayed[$ cal(L)_bold(theta) (bold(theta)') = EE_(s,a ~ pi_bold(theta))[(pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) hat(A)_pi_bold(theta) (s,a)] $]

]

// *****************************************************************************

#slide(title: "Repasando lo visto...")[

  1. Identidad de Kakade y Langford para comparar rendimientos:
   $ Delta_J = sum_s rho_(pi_bold(theta)') (s) sum_a pi_bold(theta)' (a|s) hat(A)_(pi_bold(theta))(s,a) $
  

  2. Sustituimos $rho_(pi_bold(theta)') (s)$ por $rho_(pi_bold(theta)) (s)$:
   $ Delta_J approx sum_s rho_(pi_bold(theta)) (s) sum_a pi_bold(theta)' (a|s) hat(A)_(pi_bold(theta))(s,a) $

  3. Aplicamos muestreo por importancia y llegamos al *objetivo sustituto*:

  $ Delta_J approx EE_(s,a ~ pi_bold(theta))[ r dot hat(A)_pi_bold(theta)(s,a) ] = cal(L)_bold(theta) (bold(theta)'), $ $ r = (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) $

]

// *****************************************************************************

#slide(title: "Objetivo sustituto")[

  #table(columns:3, inset:1em)[$Delta_J$][Mejora real del rendimiento.][No calculable sin ejecutar $pi_bold(theta)'$.][$cal(L)_bold(theta) (bold(theta)')$][Mejora estimada (*objetivo sustituto*)][Calculable con datos de $pi_bold(theta)$.]

]

// *****************************************************************************

#slide(title: "Objetivo sustituto")[

  #grayed[$ cal(L)_bold(theta) (bold(theta)') = EE_(s,a ~ pi_bold(theta))[(pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) hat(A)_pi_bold(theta) (s,a)] $]

  Dos propiedades importantes:

  #framed[1. Vale $0$ cuando $bold(theta)' = bold(theta)$. Si $r = 1$, la ventaja media de una política con respecto a sí misma es cero, porque $EE_(a ~ pi_bold(theta))[q_(pi_bold(theta))(s,a)] = v_pi_bold(theta)(s)$.]
  
  Es decir, si no hay cambio, la mejora estimada es nula (como debe ser).
]

// *****************************************************************************

#slide(title: "Conexión con VPG")[

  #framed[2. Su gradiente en $bold(theta)'=bold(theta)$ es exactamente el mismo que el de VPG.] 
 
  Cuando $bold(theta)' = bold(theta)$, el $r=1$ y el gradiente es:

  #grayed[$ nabla_bold(theta)' (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) =^(bold(theta)=bold(theta)') (nabla_bold(theta) pi_bold(theta) (a|s)) / (pi_bold(theta) (a|s)) = nabla_bold(theta) ln pi_bold(theta) (a|s) $]

  Visto así, VPG da un único paso de gradiente sobre $cal(L)$ y descarta los datos, mientras que TRPO aprovecha mejor esos mismos datos.

]

// *****************************************************************************

#slide(title: "Diferencias con VPG")[

  #cols[
  - *VPG* limita el tamaño de paso (_step size_)mediante distancia euclídea en el espacio de parámetros $bold(theta)$.

  - *TRPO* limita la distancia entre las distribuciones de acciones.
  ][
    #image("images/vpg_vs_trpo.png")
  ]
]

// *****************************************************************************

#slide(title:"Cota de mejora")[

  Los autores de TRPO demuestran, además, que la mejora de rendimiento real está acotada:

  #grayed[$ J(pi_bold(theta)') >=  J(pi_bold(theta)) + cal(L)_bold(theta) (bold(theta)') - C dot D^max_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) $]

  $ C = (4 epsilon gamma) / (1 - gamma)^2,\ epsilon = max_(s,a) |hat(A)_pi_bold(theta)(s,a)|,\ D_"KL"^max = max_s D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) $

]

// *****************************************************************************

#slide(title:"Cota de mejora")[

    #grayed[$ J(pi_bold(theta)') >=  J(pi_bold(theta)) + cal(L)_bold(theta) (bold(theta)') - C dot D^max_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) $]

  - La nueva política gana, como mínimo, lo que estima $cal(L)$, menos una penalización por alejarse. Esa penalización es el coste de haber usado $rho_pi_bold(theta)$ en lugar de $rho_pi_bold(theta)'$.

  - En el peor caso, la política se queda como está, pero nunca empeora (la mejora es *monótona*).

  - Se trata de una formulación teórica, *es inviable obtenerla en la práctica* (el valor de $C$ es enorme, $D_"KL"^max$ requiere recorrer todos los estados).

]

// *****************************************************************************

#slide(title:"Implementación práctica")[

 El #stress[problema de optimización] que resuelve TRPO en la práctica es:

  #grayed[$ max_(bold(theta)') cal(L)_bold(theta) (bold(theta)') = EE_(s,a ~ pi_bold(theta)) [ (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) hat(A)_pi_bold(theta)(s,a)] \
  "s.a." quad EE_(s ~ pi_bold(theta)) [D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s))] <= delta $]

  - $delta$ es un hiperparámetro que controla *cuánto puede cambiar la política* en cada iteración. Un valor típico: $delta = 0,01$.

  - Con estos cambios se pierde la garantía de mejora monótona (pasa a ser aproximada), pero se mantiene la estabilidad.

]

// *****************************************************************************

#slide(title:"Regla de actualización")[

  Aproximando $cal(L)$ de forma lineal y la KL de forma cuadrática alrededor de $bold(theta)$, los autores obtienen la #stress[regla de actualización de TRPO]:

  #grayed[$ bold(theta) <- bold(theta) + sqrt((2 delta) / (g^top F^(-1) g)) F^(-1) g $]

  donde $F^(-1) g$ es el gradiente natural ($g$ es el gradiente de $cal(L)$ y $F$ es la matriz de Fisher).

  - Esta actualización cae justo en el límite de la región de confianza *aproximada*#footnote[Véanse los detalles en el artículo original.].

]

// *****************************************************************************

#slide(title:"Regla de actualización")[

  #grayed[$ bold(theta) <- bold(theta) + sqrt((2 delta) / (g^top F^(-1) g)) F^(-1) g $]

  #emoji.warning *PROBLEMA*: la matriz de Fisher $F$ es enorme, y su inversión es inviable.

  - Los autores proponen el cálculo de $F^(-1) g$ mediante el método de *gradiente conjugado*, que permite resolver sistemas lineales sin necesidad de invertir la matriz $F$.

  - No necesitamos $F^(-1)$, sólo necesitamos el vector $x = F^(-1) g$. Calcularlo equivale a resolver el sistema lineal $F x = g$.

]

// *****************************************************************************

#slide(title:"Gradiente conjugado")[

  El #stress[gradiente conjugado] es un método iterativo: construye la solución de $F x = g$ paso a paso, sin formar ni invertir $F$.

  - En la práctica, bastan unas *10 iteraciones* para obtener una buena aproximación de $x approx F^(-1) g$.

  #framed[Pasamos de almacenar una matriz de $n times n$ a trabajar solo con vectores de tamaño $n$, siendo $n$ el número de parámetros de la red.]

]

// *****************************************************************************

#slide(title:"Búsqueda lineal")[

  La regla de actualización proviene de una *aproximación*. Si aplicamos el paso completo, la KL real podría superar $delta$, o el objetivo sustituto podría empeorar.

  Por ello, TRPO aplica una #stress[búsqueda lineal] (_backtracking line search_): 

  $ bold(theta)_k + beta^j Delta_bold(theta), quad j=0,1,2,..., quad beta in (0,1) $
  
  - Se prueba el paso completo y, si no es válido, se reduce progresivamente hasta que se cumpla:

  #grayed[$ D_"KL" (pi_bold(theta) || pi_bold(theta)') <= delta quad "y" quad cal(L)_bold(theta) (bold(theta)') > 0 $]

  - Si ningún paso es válido, la política no se actualiza.

]

// *****************************************************************************

#slide(title:"Estimación de la ventaja")[

  TRPO necesita estimar $hat(A)_pi_bold(theta) (s,a)$ para cada par $(s,a)$ recogido. Para ello, se entrena un #stress[crítico] $hat(v)_bold(omega) (s)$ que aproxima la función de valor.

  - Esto hace TRPO un algoritmo #stress[_actor-critic_].

  - La ventaja se suele estimar mediante *GAE* (_Generalized Advantage Estimation_)#footnote[El TRPO original usaba estimaciones Monte Carlo. GAE se propuso un año después y es lo habitual hoy en día.], que controla el equilibrio entre sesgo y varianza mediante un parámetro $lambda in [0,1]$.

  #framed[#emoji.books Schulman, John, et al. _High-dimensional continuous control using generalized advantage estimation_. ICLR, 2016.]

]

// *****************************************************************************

#slide(title:"GAE")[

  #stress[GAE] (_Generalized Advantage Estimation_) estima la ventaja como una suma ponderada de errores TD#footnote[No confundir este $delta_t$ con el $delta$ de la región de confianza.]:

  #grayed[$ A_t = sum_(l=0)^infinity (gamma lambda)^l delta_(t+l), quad "con" quad delta_t = r_t + gamma hat(v)_bold(omega) (s_(t+1)) - hat(v)_bold(omega) (s_t) $]

  - Si $lambda = 0$, $A_t = delta_t$ (TD de un paso) $->$ baja varianza, pero sesgado si $hat(v)_bold(omega)$ es inexacto.

  - Si $lambda = 1$, $A_t = G_t - hat(v)_bold(omega) (s_t)$ (Monte Carlo) $->$ sin sesgo, pero con alta varianza.

]

// *****************************************************************************

#slide(title:"GAE")[

    #grayed[$ A_t = sum_(l=0)^infinity (gamma lambda)^l delta_(t+l), quad "con" quad delta_t = r_t + gamma hat(v)_bold(omega) (s_(t+1)) - hat(v)_bold(omega) (s_t) $]

    #framed[$lambda$ regula cuánto confiamos en las recompensas observadas frente a las estimaciones del crítico. Un valor típico: $lambda = 0,95$.]

]
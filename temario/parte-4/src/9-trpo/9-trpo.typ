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

  #grayed[$ A(s_t,a_t) = q(s_t, a_t) - v(s_t) $]

  ][
    #image("images/funcion_ventaja.png")
  ]
  
  Es decir, describe cómo de bueno es tomar la acción $a_t$ en el estado $s_t$ comparado con elegir aleatoriamente una acción de acuerdo a la política actual.
]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #stress[VPG] (_Vanilla Policy Gradient_) es un algoritmo _on-policy_ que actualiza la política en la dirección del gradiente del rendimiento:

  #grayed[$
    nabla_bold(theta) J(pi_bold(theta)) = EE_(tau ~ pi_bold(theta)) [ sum_(t=0)^T nabla_bold(theta) ln pi_bold(theta) (a|s) A(s_t, a_t)]
  $]

  La actualización de $theta$ se realiza de la siguiente forma:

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

    #framed[3. *Cambios pequeños* en $theta$ no resultan necesariamente en cambios pequeños en $pi_bold(theta)$.]

    Limitar el tamaño de la actualización de $theta$ no garantiza que la política no cambie demasiado.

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

  #framed[#emoji.books Schulman, John, et al. _Trust region policy optimization_. International conference on Machine Learning. PMLR, 2015.]

]

// *****************************************************************************

#slide(title:"TRPO: ventajas")[

  Principales #stress[ventajas de TRPO]:

  #emoji.checkmark *Estabilidad*: evita que la política cambie demasiado en una sola actualización.

  #emoji.checkmark *Garantías teóricas*: en determinadas condiciones, mejora monotónica en el rendimiento de la política (cada actualización da lugar a una política que es al menos tan buena como la anterior).

]

// *****************************************************************************

#slide(title:"Comparación de políticas")[

  Si queremos evitar que una política cambie demasiado con respecto a otra...

  #grayed[¿Cómo podemos medir cuánto difieren dos políticas?]

]

// *****************************************************************************

#focus-slide("Divergencia KL")

// *****************************************************************************

#slide(title:"Divergencia KL")[

  La #stress[divergencia de Kullback-Leibler] (KL) es una medidade la similitud o diferencia entre dos distribuciones de probabilidad.

  - Sean $P$ y $Q$ dos distribuciones de probabilidad de una variable aleatoria discreta $x$, entonces:

  #grayed[$ D_("KL") = sum_x P(x) ln P(x) / Q(x) $]

  #text(size:15pt)[_Promedio ponderado por la diferencia logarítmica entre las probabilidades asignadas por $P$ y $Q$ a cada evento._]

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  #grayed[$ D_("KL") = sum_x P(x) ln P(x) / Q(x) $]

  - Solamente se define si $P$ y $Q$ suman 1, y si $Q(x) > 0$ para todo $x$ tal que $P(x) > 0$.

  - Es *siempre positiva*, *no  simétrica* y nula si y sólo si $P = Q$.

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  Veamos en qué consiste paso a paso ...

  - Si asignamos probabilidad $p$ a un evento, y dicho evento ocurre, su *"sorpresa"* se mide como

  #grayed[$ -ln p $]

  - Si $p=1$, la sorpresa es 0. Si $p$ es muy pequeña, la sorpresa es muy grande. 
  
  - Utilizamos $ln$ porque convierte los productos en sumas: la probabilidad de dos eventos independientes se multiplica, pero las sorpresas de dos eventos independientes se suma.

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

 Por tanto, la divergencia KL mide *cuánta sopresa extra* obtenemos al usar $Q$ para predecir cuando los datos provienen de $P$:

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

  #grayed[$ D_("KL")(P||Q) = integral_(-infinity)^infinity p(x) ln p(x)/q(x) "dx" $]

]

// *****************************************************************************

#slide(title:"Divergencia KL")[

  Una forma compacta de expresar la divergencia KL es mediante la *esperanza*:

  #grayed[$ D_"KL" (P||Q) = EE_(x ~ P)[ln P(x) - ln Q(x)] $]

  - Si no podemos sumar todos los valores, tomamos muestras de $P$, calculamos las diferencias y promediamos.

]

// *****************************************************************************

#focus-slide("Comparando políticas")

// *****************************************************************************

#slide(title:"Comparando políticas")[

  Dado que las políticas definen distribuciones de probabilidad, podemos compararlas mediante la divergencia KL:

  #grayed[$ D_"KL" (pi_bold(theta) || pi_bold(theta)') = EE_(a ~ pi_bold(theta))[ln pi_bold(theta) (a|s) - ln pi_bold(theta)' (a|s)] $]
]

// *****************************************************************************

#slide(title:"Comparando políticas")[

  #grayed[$ D_"KL" (pi_bold(theta) || pi_bold(theta)') = EE_(a ~ pi_bold(theta))[ln pi_bold(theta) (a|s) - ln pi_bold(theta)' (a|s)] $]

  - Tomando las acciones que la política anterior $pi_bold(theta)$ habría tomado, medimos la diferencia entre la probabilidad que asigna a esas acciones y la probabilidad que asigna la nueva política $pi_bold(theta)'$

  - $pi_bold(theta)'$ puede cambiar sus preferencias, pero no puedo considerar casi imposibles las acciones que $pi_bold(theta)$ tomaba con frecuencia.
]

// *****************************************************************************

#slide(title: "Formulación de TRPO")[

  TRPO resuelve, en cada iteración, el siguiente #stress[problema de optimización]:

  #grayed[$ max_(bold(theta)) EE_(s,a ~ pi_bold(theta)) [ (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) A(s,a)] $]
  
  sujeto a:

  #grayed[$ EE_(s ~ pi_bold(theta)) [D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) <= delta] $]

  - Un valor t

]

// *****************************************************************************

#slide(title: "Formulación de TRPO")[

  #grayed[$ max_(bold(theta)) EE_(s,a ~ pi_bold(theta)) [ (pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s)) A(s,a)] \
  s.t. #v(1cm) EE_(s ~ pi_bold(theta)) [D_"KL" (pi_bold(theta) (dot|s) || pi_bold(theta)' (dot|s)) <= delta] $]

  - El objetivo es una estimación de cuánto mejoraría $pi_bold(theta)'$ usando datos de $pi_bold(theta)$.
  - El cociente de importancia $(pi_bold(theta)' (a|s)) / (pi_bold(theta) (a|s))$ corrige el sesgo introducido al usar datos de la política anterior (_importance sampling_).
  - $A(s,a)$ es la ventaja: cuanto mejor fue la acción $a$ en el estado $s$ comparado con la política actual, más queremos favorecerla.

]
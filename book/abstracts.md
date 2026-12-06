# Chapter Abstracts

Reliability Analysis with R: A Companion Guide

Each abstract below summarizes one chapter of the book and is written to stand on its own, without cross-references or citations, so it can be used wherever a chapter is listed or described. When a chapter changes, update its abstract in the same change.

This file is not part of the rendered book.

## Chapter 1: Reliability, Availability, and Maintainability (RAM)

Reliability, availability, and maintainability (RAM) are the basic measures of how well equipment performs: how often it fails, how much of the time it can be used, and how quickly it can be restored. This chapter defines time-based reliability and availability, mean time to repair (MTTR), mean time to failure (MTTF), mean time between failures (MTBF), and the failure rate, and shows how MTBF and MTTR together set inherent availability. Assuming a constant failure rate leads to the exponential distribution, which gives the probability that an item survives to a given time and its B10 life, the time by which 10% of a population has failed. The chapter then shows when a constant failure rate is the wrong model, using the Weibull distribution and the bathtub curve, and closes with the reliability of components arranged in series and in parallel. The examples follow a factory's fleet of pumps and use R and the ReliaLearnR helper functions.

## Chapter 2: Reliability Block Diagrams

A reliability block diagram (RBD) shows what a system needs in order to work, and combines the reliabilities of its parts into the reliability of the whole. This chapter derives the reliability of series systems, where every part must work, and of parallel systems, where one working part is enough, and shows how to reduce mixed systems step by step. It covers k-out-of-n systems, such as a cooling tower that needs two of its three fans, using the binomial distribution, and the mean time to failure of series and redundant systems, including the difference between active and standby redundancy. Because all of these results assume that parts fail independently, the chapter then shows how common cause failures, modeled with the beta factor, put a ceiling on what redundancy can achieve, and why diversity and separation are the remedy. Fault tree analysis is introduced as the same logic seen from the failure side. A case study combines everything into a factory's cooling-water system, finds its weakest subsystem, and compares two possible improvements. The examples use R and the DiagrammeR package.

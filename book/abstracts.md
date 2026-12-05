# Chapter Abstracts

Reliability Analysis with R: A Companion Guide

Each abstract below summarizes one chapter of the book and is written to stand on its own, without cross-references or citations, so it can be used wherever a chapter is listed or described. When a chapter changes, update its abstract in the same change.

This file is not part of the rendered book.

## Chapter 1: Reliability, Availability, and Maintainability (RAM)

Reliability, availability, and maintainability (RAM) are the basic measures of how well equipment performs: how often it fails, how much of the time it can be used, and how quickly it can be restored. This chapter defines time-based reliability and availability, mean time to repair (MTTR), mean time to failure (MTTF), mean time between failures (MTBF), and the failure rate, and shows how MTBF and MTTR together set inherent availability. Assuming a constant failure rate leads to the exponential distribution, which gives the probability that an item survives to a given time and its B10 life, the time by which 10% of a population has failed. The chapter then shows when a constant failure rate is the wrong model, using the Weibull distribution and the bathtub curve, and closes with the reliability of components arranged in series and in parallel. The examples follow a factory's fleet of pumps and use R and the ReliaLearnR helper functions.

import React from "react";
import Head from "next/head";
import Header from "../components/Header";
import Hero from "../components/Hero";
import Features from "../components/Features";
import ToolsGrid from "../components/ToolsGrid";
import Installation from "../components/Installation";
import LearningPath from "../components/LearningPath";
import Footer from "../components/Footer";

export default function Home() {
  return (
    <>
      <Head>
        <title>
          DevOps Environment Toolkit v2.0.0 - Enterprise-Grade Secure DevOps Setup
        </title>
        <meta
          name="description"
          content="Enterprise-grade DevOps environment setup with advanced security, reliability, and monitoring features. Get all essential tools installed, configured, and verified with TLS verification, rollback capabilities, and automated health checks."
        />
        <meta
          name="keywords"
          content="devops enterprise, devops security, devops monitoring, docker security, kubernetes security, terraform security, ansible security, devops automation, devops compliance, enterprise devops, production-ready, secure development"
        />
        <meta
          property="og:title"
          content="DevOps Environment Toolkit v2.0.0 - Enterprise-Grade Secure Setup"
        />
        <meta
          property="og:description"
          content="Enterprise-grade DevOps environment setup with advanced security, reliability, and monitoring features"
        />
        <meta property="og:type" content="website" />
        <meta name="twitter:card" content="summary_large_image" />
        <meta
          name="twitter:title"
          content="DevOps Environment Toolkit v2.0.0 - Enterprise-Grade Setup"
        />
        <meta
          name="twitter:description"
          content="Enterprise-grade DevOps environment setup with advanced security and reliability features"
        />
        <meta
          name="viewport"
          content="width=device-width, initial-scale=1, maximum-scale=1"
        />
      </Head>

      <div className="min-h-screen modern-bg dark:modern-bg transition-colors duration-300 overflow-x-hidden">
        <Header />
        <main>
          <Hero />
          <Features />
          <ToolsGrid />
          <Installation />
          <LearningPath />
        </main>
        <Footer />
      </div>
    </>
  );
}

import React from "react";
import { motion } from "framer-motion";
import {
  Zap,
  Shield,
  Clock,
  Users,
  Code,
  Database,
  ChevronRight,
  Lock,
  Activity,
  CheckCircle,
  AlertTriangle,
} from "lucide-react";

const Features = () => {
  const features = [
    {
      icon: Lock,
      title: "Enterprise-Grade Security",
      description:
        "TLS verification, credential scanning, and automatic rollback protection with comprehensive security validation.",
      iconColor: "text-red-500 dark:text-red-400",
      bgColor: "bg-red-50 dark:bg-red-900/20",
    },
    {
      icon: Activity,
      title: "Advanced Health Monitoring",
      description:
        "Real-time diagnostics, automated health checks, and JSON reporting for CI/CD integration.",
      iconColor: "text-blue-500 dark:text-blue-400",
      bgColor: "bg-blue-50 dark:bg-blue-900/20",
    },
    {
      icon: CheckCircle,
      title: "Enhanced Reliability",
      description:
        "Automatic backup creation, rollback capabilities, and comprehensive error recovery mechanisms.",
      iconColor: "text-green-500 dark:text-green-400",
      bgColor: "bg-green-50 dark:bg-green-900/20",
    },
    {
      icon: Zap,
      title: "Lightning Fast Setup",
      description:
        "Get your entire DevOps environment running on your local machine in under 5 minutes with enhanced installer.",
      iconColor: "text-yellow-500 dark:text-yellow-400",
      bgColor: "bg-yellow-50 dark:bg-yellow-900/20",
    },
    {
      icon: Users,
      title: "Collaborative Learning",
      description:
        "Consistent environments with version checking and update notifications for team collaboration.",
      iconColor: "text-purple-500 dark:text-purple-400",
      bgColor: "bg-purple-50 dark:bg-purple-900/20",
    },
    {
      icon: Code,
      title: "Production-Ready Tools",
      description:
        "Enterprise-grade configurations with security best practices and production readiness.",
      iconColor: "text-pink-500 dark:text-pink-400",
      bgColor: "bg-pink-50 dark:bg-pink-900/20",
    },
    {
      icon: Database,
      title: "Complete Automation Stack",
      description:
        "From containers to monitoring, CI/CD to databases - everything for modern DevOps workflows.",
      iconColor: "text-orange-500 dark:text-orange-400",
      bgColor: "bg-orange-50 dark:bg-orange-900/20",
    },
    {
      icon: AlertTriangle,
      title: "Security Compliance",
      description:
        "Built-in security scanning, permission validation, and compliance checking features.",
      iconColor: "text-indigo-500 dark:text-indigo-400",
      bgColor: "bg-indigo-50 dark:bg-indigo-900/20",
    },
  ];

  return (
    <section
      id="features"
      className="py-20 px-4 modern-bg relative overflow-hidden"
    >
      <div className="max-w-6xl mx-auto">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6 }}
          viewport={{ once: true, margin: "-100px" }}
          className="text-center mb-16"
        >
          <div className="inline-flex items-center gap-2 px-3 py-1 mb-4 bg-blue-50 dark:bg-blue-900/20 text-modern-primary dark:text-modern-dark-primary rounded-full border border-blue-100 dark:border-blue-800/50">
            <span className="text-sm font-medium">Why Choose Us</span>
          </div>

          <h2 className="text-3xl md:text-4xl lg:text-5xl font-bold mb-6 text-modern-text dark:text-modern-dark-text font-display">
            Enterprise-Grade Features for
            <span className="gradient-text">Secure DevOps</span>
          </h2>

          <p className="text-lg md:text-xl text-modern-text-light dark:text-modern-dark-text-dim max-w-3xl mx-auto">
            Experience the power of modern DevOps tools with enterprise-grade security,
            reliability, and monitoring designed for production environments.
          </p>
        </motion.div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 lg:gap-8">
          {features.map((feature, index) => (
            <motion.div
              key={index}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: index * 0.1 }}
              viewport={{ once: true, margin: "-100px" }}
              className="card card-hover group"
            >
              <div
                className={`w-12 h-12 rounded-md ${feature.bgColor} flex items-center justify-center mb-4 transition-transform duration-300 group-hover:scale-110`}
              >
                <feature.icon className={`w-6 h-6 ${feature.iconColor}`} />
              </div>

              <h3 className="text-lg font-semibold text-modern-text dark:text-modern-dark-text mb-3 font-display">
                {feature.title}
              </h3>

              <p className="text-modern-text-light dark:text-modern-dark-text-dim leading-relaxed mb-4">
                {feature.description}
              </p>

              <div className="mt-auto pt-2 opacity-0 transform translate-y-2 transition-all duration-300 group-hover:opacity-100 group-hover:translate-y-0">
                <div className="inline-flex items-center text-modern-primary dark:text-modern-dark-primary font-medium">
                  <span>Learn more</span>
                  <ChevronRight className="w-4 h-4 ml-1 transition-transform group-hover:translate-x-1" />
                </div>
              </div>
            </motion.div>
          ))}
        </div>
      </div>

      {/* Decorative background elements */}
      <div className="absolute top-40 -right-40 w-80 h-80 bg-modern-accent/5 dark:bg-modern-accent/10 rounded-full blur-3xl"></div>
      <div className="absolute -bottom-20 -left-20 w-60 h-60 bg-modern-primary/5 dark:bg-modern-primary/10 rounded-full blur-3xl"></div>
    </section>
  );
};

export default Features;

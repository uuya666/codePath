import { categoryIconSrc } from './categoryIcons'

/**
 * 课程图标：一门课对应一个技术标识，取自 Devicon（`public/icons/courses`，MIT，见同目录 NOTICE.md）。
 * 键是课程 slug；新增课程时在这里登记，未登记的回落到内容域图标，不会出现空图。
 */
const COURSE_ICONS: Record<string, string> = {
  'java-backend-basics': 'java',
  'common-interview-questions': 'stackoverflow',
  'llm-prompt-basics': 'huggingface',
  'rag-agent-basics': 'python',
  'llm-eval-safety': 'jupyter',
  'typescript-frontend-basics': 'typescript',
  'sql-jpa-basics': 'hibernate',
  'sse-stream-basics': 'nodejs',
  'git-ci-basics': 'git',
  'test-doubles-basics': 'jest',
  'vue-component-basics': 'vuejs',
  'spring-web-basics': 'spring',
  'api-auth-basics': 'oauth',
  'mq-basics': 'rabbitmq',
  'observability-basics': 'grafana',
  'integration-e2e-basics': 'playwright',
  'campus-interview-flow': 'jira',
  'http-rest-basics': 'swagger',
  'frontend-web-basics': 'html5',
  'redis-cache-basics': 'redis',
  'docker-deploy-basics': 'docker',
  'junit-basics': 'junit',
  // 主流技术栈补课（V33）
  'python-basics': 'python',
  'python-data-automation': 'pandas',
  'mysql-database-basics': 'mysql',
  'mysql-index-tuning': 'mysql',
  'nodejs-server-basics': 'nodejs',
  'javascript-core': 'javascript',
  'linux-command-line': 'linux',
}

/** 课程卡片图标：优先课程专属的 Devicon，其次内容域图标 */
export function courseIconSrc(slug?: string | null, categoryCode?: string | null): string {
  const file = COURSE_ICONS[(slug || '').toLowerCase()]
  return file ? `/icons/courses/${file}.svg` : categoryIconSrc(categoryCode)
}

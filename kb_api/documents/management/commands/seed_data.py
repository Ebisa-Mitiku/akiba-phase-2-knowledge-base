import random

from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils.text import slugify

from documents.models import Category, Document, Tag


SAMPLE_CATEGORIES = [
    ('Python Programming', 'Core Python idioms, typing, async, and tooling.'),
    ('Django Development', 'Models, ORM queries, migrations, admin, and views.'),
    ('PostgreSQL & Databases', 'Indexing, query plans, constraints, and normalization.'),
    ('API Development', 'REST conventions, pagination, filtering, and error handling.'),
    ('Authentication & Security', 'Sessions, JWT, permissions, and secrets management.'),
    ('Testing & QA', 'Pytest, Django TestCase, fixtures, and coverage.'),
]

SAMPLE_TAGS = [
    'Python',
    'Django',
    'PostgreSQL',
    'SQL',
    'ORM',
    'REST API',
    'Indexing',
    'Authentication',
    'Security',
    'Testing',
    'Performance',
    'Optimization',
]

TITLE_PREFIXES = [
    'Getting Started with',
    'Deep Dive into',
    'Best Practices for',
    'Troubleshooting',
    'Optimizing',
    'Securing',
    'Testing',
    'Scaling',
    'Understanding',
    'Refactoring',
]

TITLE_TOPICS = [
    'Django ORM Queries',
    'Django Migrations',
    'Django Admin Workflows',
    'PostgreSQL Indexes',
    'N+1 Query Prevention',
    'REST Endpoint Design',
    'Token Authentication',
    'Environment Configuration',
    'Unit Test Fixtures',
    'Database Transactions',
    'Serializer Validation',
    'QuerySet Evaluation',
]


class Command(BaseCommand):
    help = 'Seed the database with sample authors, categories, tags, and 1,000+ documents.'

    def add_arguments(self, parser) -> None:
        parser.add_argument(
            '--documents',
            type=int,
            default=1000,
            help='Number of Document records to create (default: 1000).',
        )
        parser.add_argument(
            '--clear',
            action='store_true',
            help='Delete existing Document, Category, and Tag rows before seeding.',
        )

    @transaction.atomic
    def handle(self, *args, **options) -> None:
        doc_count = options['documents']
        rng = random.Random(42)

        if options['clear']:
            Document.objects.all().delete()
            Category.objects.all().delete()
            Tag.objects.all().delete()
            self.stdout.write(self.style.WARNING('Cleared existing documents, categories, and tags.'))

        # 1. Authors (6 users)
        User = get_user_model()
        author_specs = [
            ('abebe_dev', 'abebe@akibadocs.dev'),
            ('selam_backend', 'selam@akibadocs.dev'),
            ('dawit_sql', 'dawit@akibadocs.dev'),
            ('hana_qa', 'hana@akibadocs.dev'),
            ('yonas_api', 'yonas@akibadocs.dev'),
            ('lina_docs', 'lina@akibadocs.dev'),
        ]
        authors = []
        for username, email in author_specs:
            user, created = User.objects.get_or_create(
                username=username,
                defaults={'email': email},
            )
            if created:
                user.set_unusable_password()
                user.save(update_fields=['password'])
            authors.append(user)

        # 2. Categories (6 categories)
        categories = []
        for name, description in SAMPLE_CATEGORIES:
            category, _ = Category.objects.get_or_create(
                name=name,
                defaults={'description': description},
            )
            categories.append(category)

        # 3. Tags (12 tags)
        tags = []
        for tag_name in SAMPLE_TAGS:
            tag, _ = Tag.objects.get_or_create(name=tag_name)
            tags.append(tag)

        # 4. Documents (default: 1,000)
        existing_count = Document.objects.count()
        docs_to_create = []
        for idx in range(1, doc_count + 1):
            seq = existing_count + idx
            prefix = rng.choice(TITLE_PREFIXES)
            topic = rng.choice(TITLE_TOPICS)
            title = f'{prefix} {topic} #{seq}'
            slug = slugify(title)

            # Vary view counts including 0, low (1-99), and high (>100)
            bucket = idx % 10
            if bucket == 0:
                views = 0
            elif bucket < 4:
                views = rng.randint(1, 100)
            else:
                views = rng.randint(101, 2500)

            category = None if idx % 25 == 0 else rng.choice(categories)
            is_published = (idx % 4 != 0)  # ~75% published, ~25% unpublished

            body = (
                f'This knowledge base guide covers {topic.lower()} in detail (article #{seq}). '
                f'It explains practical patterns, PostgreSQL behavior, and Django best practices '
                f'for building maintainable support documentation APIs.'
            )

            docs_to_create.append(
                Document(
                    title=title,
                    slug=slug,
                    body=body,
                    author=rng.choice(authors),
                    category=category,
                    is_published=is_published,
                    views=views,
                )
            )

        created_docs = Document.objects.bulk_create(docs_to_create, batch_size=500)

        # 5. Many-to-many Tag assignments (1 to 4 tags per document)
        through_model = Document.tags.through
        m2m_links = []
        for doc in created_docs:
            chosen_tags = rng.sample(tags, k=rng.randint(1, 4))
            for tag in chosen_tags:
                m2m_links.append(through_model(document_id=doc.id, tag_id=tag.id))

        through_model.objects.bulk_create(m2m_links, batch_size=1000, ignore_conflicts=True)

        self.stdout.write(
            self.style.SUCCESS(
                f'Seeded {len(authors)} authors, {len(categories)} categories, '
                f'{len(tags)} tags, {len(created_docs)} documents, and '
                f'{len(m2m_links)} document-tag links.'
            )
        )

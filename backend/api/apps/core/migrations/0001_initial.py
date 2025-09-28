from django.db import migrations, models
import uuid


class Migration(migrations.Migration):
    initial = True

    dependencies = []

    operations = [
        migrations.CreateModel(
            name="Book",
            fields=[
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("deleted_at", models.DateTimeField(blank=True, null=True)),
                ("id", models.UUIDField(default=uuid.uuid4, editable=False, primary_key=True, serialize=False)),
                ("client_id", models.UUIDField(default=uuid.uuid4, editable=False)),
                ("name", models.CharField(max_length=255)),
            ],
        ),
        migrations.CreateModel(
            name="Volume",
            fields=[
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("deleted_at", models.DateTimeField(blank=True, null=True)),
                ("id", models.UUIDField(default=uuid.uuid4, editable=False, primary_key=True, serialize=False)),
                ("client_id", models.UUIDField(default=uuid.uuid4, editable=False)),
                ("name", models.CharField(max_length=255)),
                ("sort_index", models.IntegerField(default=0)),
                ("book", models.ForeignKey(on_delete=models.deletion.CASCADE, related_name="volumes", to="core.book")),
            ],
        ),
        migrations.CreateModel(
            name="Article",
            fields=[
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("deleted_at", models.DateTimeField(blank=True, null=True)),
                ("id", models.UUIDField(default=uuid.uuid4, editable=False, primary_key=True, serialize=False)),
                ("client_id", models.UUIDField(default=uuid.uuid4, editable=False)),
                ("title", models.CharField(max_length=255)),
                ("type", models.CharField(choices=[("txt", "Text"), ("markdown", "Markdown")], default="txt", max_length=16)),
                ("content_raw", models.TextField(blank=True, default="")),
                ("content_html", models.TextField(blank=True, default="")),
                ("word_count", models.IntegerField(default=0)),
                ("sort_index", models.IntegerField(default=0)),
                ("book", models.ForeignKey(on_delete=models.deletion.CASCADE, related_name="articles", to="core.book")),
                ("volume", models.ForeignKey(on_delete=models.deletion.CASCADE, related_name="articles", to="core.volume")),
            ],
            options={"indexes": [models.Index(fields=["updated_at"], name="core_articl_update_0d5be8_idx"), models.Index(fields=["title"], name="core_articl_title_6c1a58_idx")]},
        ),
    ]



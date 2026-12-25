#
#  File        : Makefile
#  Description : Build the Millstone Social website with Hugo and publish it
#                to an S3 bucket served through CloudFront at
#                www.millstonesocial.com (also answering at jjmrg.com).
#
#  make            build the site into website/dist
#  make serve      run the local preview at http://localhost:1313/
#  make publish    build, upload to S3, and clear the CloudFront cache
#  make bucket     one-time: create and configure the S3 bucket
#

#
# Site settings
# DOMAIN is the site's official address: every link, canonical address and
# the sitemap use it.
DOMAIN=www.millstonesocial.com
SITEURL=https://$(DOMAIN)/
REGION=us-east-2
# The bucket keeps its original name; both distributions serve from it.
BUCKET=jjmrg.com
REMOTEBUCKET=s3://$(BUCKET)/

# CloudFront distributions to clear after each upload:
#  E3G8MHALURT049  millstonesocial.com, www.millstonesocial.com
#  EG0E8MAK5D8R    jjmrg.com, www.jjmrg.com
DISTRIBUTIONS=E3G8MHALURT049 EG0E8MAK5D8R

#
# Tools and directories
HUGO=hugo
AWS=aws
SOURCEDIR=website
TARGETDIR=$(SOURCEDIR)/dist

# Cache lifetimes: pages are re-checked after 5 minutes; images, fonts and
# fingerprinted CSS can be kept for a day.
HTMLCACHE=public, max-age=300
ASSETCACHE=public, max-age=86400

.PHONY: all build serve publish upload invalidate bucket clean

all: build

build:
	$(HUGO) --source $(SOURCEDIR) --minify --cleanDestinationDir \
		--destination dist --baseURL $(SITEURL)

serve:
	$(HUGO) server --source $(SOURCEDIR)

publish: build upload invalidate

# Publish to AWS
#  Pass 1: everything except HTML, compared by size only, since every Hugo
#          build refreshes mtimes and would otherwise re-upload every image.
#  Pass 2: HTML, always uploaded (it is small, and an edit may not change size).
upload:
	$(AWS) s3 sync $(TARGETDIR) $(REMOTEBUCKET) --delete --size-only \
		--exclude "*.html" --cache-control "$(ASSETCACHE)"
	$(AWS) s3 sync $(TARGETDIR) $(REMOTEBUCKET) --delete \
		--exclude "*" --include "*.html" --cache-control "$(HTMLCACHE)"

invalidate:
	@for d in $(DISTRIBUTIONS); do \
		echo "Clearing CloudFront cache for $$d"; \
		$(AWS) cloudfront create-invalidation --distribution-id $$d \
			--paths "/*" --query 'Invalidation.Id' --output text || exit 1; \
	done

# One-time bucket setup: a public static-website bucket, like patrickmcdaniel.org.
# New buckets have ACLs disabled, so access comes from a bucket policy instead
# of "--acl public-read".
bucket:
	$(AWS) s3api create-bucket --bucket $(BUCKET) --region $(REGION) \
		--create-bucket-configuration LocationConstraint=$(REGION)
	$(AWS) s3api put-public-access-block --bucket $(BUCKET) \
		--public-access-block-configuration \
		BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=false,RestrictPublicBuckets=false
	$(AWS) s3api put-bucket-policy --bucket $(BUCKET) --policy \
		'{"Version":"2012-10-17","Statement":[{"Sid":"PublicRead","Effect":"Allow","Principal":"*","Action":"s3:GetObject","Resource":"arn:aws:s3:::$(BUCKET)/*"}]}'
	$(AWS) s3 website $(REMOTEBUCKET) --index-document index.html --error-document 404.html
	@echo "Website endpoint: http://$(BUCKET).s3-website.$(REGION).amazonaws.com"

clean:
	rm -rf $(TARGETDIR)

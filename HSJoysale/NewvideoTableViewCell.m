//
//  NewvideoTableViewCell.m
//  HSJoysale
//
//  Created by HTS-Air on 04/10/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import "NewvideoTableViewCell.h"
#import "NewvideoCollectionViewCell.h"
#import "AppDelegate.h"


@implementation NewvideoTableViewCell



- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // Create and configure the UICollectionView layout
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.itemSize = CGSizeMake(80, 100);
        layout.minimumLineSpacing = 10;
        
        // Initialize the UICollectionView with the layout
        self.categoryCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        self.categoryCollectionView.delegate = self;
        self.categoryCollectionView.dataSource = self;
        self.categoryCollectionView.showsHorizontalScrollIndicator = NO;
        self.categoryCollectionView.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        
        // Register the custom collection view cell
        [self.categoryCollectionView registerClass:[NewvideoCollectionViewCell class] forCellWithReuseIdentifier:@"NewvideoCollectionViewCell"];
        
        // Add the collection view to the content view of the cell
        [self.contentView addSubview:self.categoryCollectionView];
        
        // Set up constraints or frames (you can also use Auto Layout here)
        self.categoryCollectionView.frame = self.contentView.bounds;
        self.categoryCollectionView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        
        NSArray *categoryData = [delegate.getcategoryDict objectForKey:@"category"];
        delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.categoryCollectionView reloadData];
        });
    }
    return self;
}

// Set the category data and reload the collection view
- (void)setCategoryData:(NSArray *)data {
    _categoryData = data;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.categoryCollectionView reloadData];
    });
}

#pragma mark - UICollectionView DataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
//    NSDictionary *categoryData = [delegate.getcategoryDict objectForKey:@"category"];
//    NSLog(@"getcategoryDict %@",categoryData);
    NSArray *categoryDatam = [delegate.getcategoryDict objectForKey:@"category"];

    return categoryDatam.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    NewvideoCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"NewvideoCollectionViewCell" forIndexPath:indexPath];
    
    // Configure the collection view cell
    NSArray *categoryDatam = [delegate.getcategoryDict objectForKey:@"category"];

    NSDictionary *categoryDict = [categoryDatam objectAtIndex:indexPath.row];
    NSString *cat_imgstr = [categoryDict objectForKey:@"category_img"];
    cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
    
    [cell.categoryImageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    cell.categoryLabel.text = [categoryDict objectForKey:@"category_name"];
    [cell.categoryLabel setFont:[UIFont fontWithName:appFontBold size:14]];
    [cell.categoryLabel setTextColor:[UIColor blackColor]];
    [cell.categoryLabel setTextAlignment:NSTextAlignmentCenter];

    
    return cell;
}

#pragma mark - UICollectionView Delegate

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    // Handle category selection
    NSLog(@"Category selected: %@", [self.categoryData objectAtIndex:indexPath.row]);
    self.currentRow = indexPath.row;
    if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndex:)]) {
        [self.delegate didSelectItemAtIndex:indexPath.row];
    }

}

@end


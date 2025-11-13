//
//  ParentFilterPage.m
//  HSJoysale
//
//  Created by HTS-Product on 17/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "ParentFilterPage.h"
#import "ChildFilterPage.h"

@interface ParentFilterPage ()<UITextFieldDelegate>

@end

@implementation ParentFilterPage

- (void)viewDidLoad {
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    
    //Function call
    [self barButtonFunction];
    
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    listTableview.delegate = self;
    listTableview.dataSource = self;
    [listTableview setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-115)];

    //Functionality
//    _listArray =  [[NSMutableArray alloc]initWithCapacity:0];
 

    
    filterType = [self.filterDict valueForKey:@"type"];
    listArray = [[NSMutableArray alloc] init];
    listMainArray = [[NSMutableArray alloc] init];
    listTempArray = [[NSMutableArray alloc] init];

    if ([self.viewType isEqualToString:@"search"]) {
        filterParams = [[NSMutableDictionary alloc] initWithDictionary:[[delegate.HomeSearchArray objectAtIndex:10]objectAtIndex:self.selectedIndex]];
    }else{
        filterParams = [[NSMutableDictionary alloc] initWithDictionary:[[delegate.postProductArray objectAtIndex:16]objectAtIndex:self.selectedIndex]];
    }
    

    [listArray addObjectsFromArray:[self.filterDict valueForKey:@"values"]];
    [listMainArray addObjectsFromArray:[self.filterDict valueForKey:@"values"]];
    [listTempArray addObjectsFromArray:[self.filterDict valueForKey:@"values"]];

    if ([filterType isEqualToString:@"multilevel"]){
        selected_parent_id = [filterParams valueForKey:@"subparent_id"];
    }else{
        selected_parent_id = [filterParams valueForKey:@"child_id"];
    }
    
    
    [listTableview reloadData];

    
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[self.filterDict valueForKey:@"label"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
  
    //search view
    UIView * searchView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 50)];
    searchView.backgroundColor = AppThemeColor;
    
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,40, 40)];

    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    UITextField * searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 5, delegate.windowWidth-40, 40)];
    searchTF.backgroundColor = whitecolor;
    searchTF.placeholder = [delegate.languageDict valueForKey:@"search"];
    searchTF.layer.cornerRadius = 5.0f;
    searchTF.clipsToBounds = true;
    searchTF.font = [UIFont fontWithName:appFontRegular size:16];
    searchTF.borderStyle = UITextBorderStyleNone;
    searchTF.clearButtonMode = UITextFieldViewModeWhileEditing;
    searchTF.leftView = searchIconView;
    searchTF.leftViewMode = UITextFieldViewModeAlways;
    searchTF.delegate = self;
    [searchView addSubview:searchTF];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    [self.view addSubview:searchView];

}

#pragma mark Back Button action

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 51;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [listArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    NSDictionary * filter = [listArray objectAtIndex:indexPath.row];

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    cell.accessoryType = UITableViewCellAccessoryNone;

    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
 
    UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
    [subcategoryLbl setFrame:CGRectMake(20,0,delegate.windowWidth-40,50)];
    if ([filterType isEqualToString:@"multilevel"]) {
        [subcategoryLbl setText:[filter objectForKey:@"parent_label"]];
    }else{
        [subcategoryLbl setText:[filter objectForKey:@"name"]];
    }
    [subcategoryLbl setTextColor:headercolor];
    [subcategoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [contentview addSubview:subcategoryLbl];
    
    UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
 
    UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
    if ([filterType isEqualToString:@"multilevel"]) {
        [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];
        [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
        [contentview addSubview:dropdwnImg];
        [checkiconimg setFrame:CGRectMake(delegate.windowWidth-70, 15, 20, 20)];

        if ([selected_parent_id isEqualToString:[filter objectForKey:@"parent_id"]]) {
            [subcategoryLbl setTextColor:AppThemeColor];
            [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
            [contentview addSubview:checkiconimg];
        }
        
    }else{
        [checkiconimg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];

        if ([selected_parent_id isEqualToString:[filter objectForKey:@"id"]]) {
            [subcategoryLbl setTextColor:AppThemeColor];
            [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
            [contentview addSubview:checkiconimg];
        }
    }
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [subcategoryLbl setTextAlignment:NSTextAlignmentRight];
        if ([filterType isEqualToString:@"multilevel"]) {
            [checkiconimg setFrame:CGRectMake(40, 15, 20, 20)];
        }else{
            [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
        }
        [dropdwnImg setFrame:CGRectMake(10, 15, 20, 20)];
        [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
    }
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary * filter = [listArray objectAtIndex:indexPath.row];
    if ([self.viewType isEqualToString:@"search"]) {
        filterParams = [[NSMutableDictionary alloc] initWithDictionary:[[delegate.HomeSearchArray objectAtIndex:10]objectAtIndex:self.selectedIndex]];
    }else{
        filterParams = [[NSMutableDictionary alloc] initWithDictionary:[[delegate.postProductArray objectAtIndex:16]objectAtIndex:self.selectedIndex]];
    }
    if ([filterType isEqualToString:@"multilevel"]) {
        [filterParams removeObjectForKey:@"subparent_label"];
        [filterParams removeObjectForKey:@"subparent_id"];
        [filterParams setObject:[filter objectForKey:@"parent_label"] forKey:@"subparent_label"];
        [filterParams setObject:[filter objectForKey:@"parent_id"] forKey:@"subparent_id"];
        selected_parent_id = [filter objectForKey:@"parent_id"];
        ChildFilterPage * filterObj = [[ChildFilterPage alloc] initWithNibName:@"ChildFilterPage" bundle:nil];
        [filterObj setSelectedIndex:self.selectedIndex];
        [filterObj setViewType:self.viewType];
        [filterObj setChildDict:filter];
        [self.navigationController pushViewController:filterObj animated:NO];
        
    }else{
        [filterParams removeObjectForKey:@"child_label"];
        [filterParams removeObjectForKey:@"child_id"];
        [filterParams setObject:[filter objectForKey:@"name"] forKey:@"child_label"];
        [filterParams setObject:[filter objectForKey:@"id"] forKey:@"child_id"];
        selected_parent_id = [filter objectForKey:@"id"];
        [self.navigationController popViewControllerAnimated:true];
    }
    if ([self.viewType isEqualToString:@"search"]) {

        [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:self.selectedIndex withObject:filterParams];
    }else{
//        [[delegate.postProductArray objectAtIndex:16] replaceObjectAtIndex:self.selectedIndex withObject:filterParams];
        // Check if the array is mutable
        NSMutableArray *mutableArray = [[delegate.postProductArray objectAtIndex:16] mutableCopy];

        // Replace the object at the selected index
        [mutableArray replaceObjectAtIndex:self.selectedIndex withObject:filterParams];

        // Set the modified array back to the original array if needed
        [delegate.postProductArray replaceObjectAtIndex:16 withObject:mutableArray];

    }
    [listTableview reloadData];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


- (void)dealloc {
    [MainView release];
    [listTableview release];
    [super dealloc];
}

//text field delegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}
-(BOOL)textFieldShouldClear:(UITextField *)textField
{
    textField.text = @"";
    [textField resignFirstResponder];
    [listArray  removeAllObjects];
    listArray = [listMainArray mutableCopy];
    [self checkListAvailability];
    return NO;
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    // NSLog(@"textfield %@ and replace string %ta@",textField,string);
    if ([listMainArray count]==0) {
    }else{
        NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        listTableview.hidden = NO;
        [listArray  removeAllObjects];// remove all data that belongs to previous search
        if([newString isEqualToString:@""]||newString ==nil){
            listTableview.hidden = NO;
            listArray = [listMainArray mutableCopy];
            [self checkListAvailability];
            return YES;
        }
        NSInteger counter = 0;
        for(NSDictionary *dict in listTempArray){
            NSString *name = [[NSString alloc] init];
            if ([filterType isEqualToString:@"multilevel"]) {
                name = [dict valueForKey:@"parent_label"];
            }else{
                name = [dict valueForKey:@"name"];
            }
            NSRange check = [name rangeOfString:newString options:NSCaseInsensitiveSearch];
            if(check.location != NSNotFound)
                [listArray addObject:dict];
            counter++;
        }
        [self checkListAvailability];
    }
    return YES;
}


#pragma check User interest
-(void)checkListAvailability{
    if ([listArray count]==0) {
        [listTableview setHidden:YES];
    }else{
        [listTableview setHidden:NO];
        [listTableview reloadData];
    }
}

@end

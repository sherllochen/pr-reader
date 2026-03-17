# Pull Request #18808: Update Community Link page with the branch data

**Author:** junjie-BEN

**Description:**
## What
- Name SVG attributes the React way.
- Update Community Link page with the branch data

## Why
- Fix warnings about `invalid DOM property`.
<img width="703" height="170" alt="image" src="https://github.com/user-attachments/assets/7a05c3c2-e3cb-4bb0-afa4-373131a6809e" />
- Integration the API for the current branch data.

## How to test
Because the backend endpoint is not ready yet, so we should mock the response in Chrome devtools for testing.
The response data can be:
```
{
    "branch": {
        "name": "Corparate Bank Beaconsfield District",
        "number": "0811222323",
        "type": "corparate"
    }
}
```
<img width="1215" height="822" alt="image" src="https://github.com/user-attachments/assets/2acef2bd-725c-408f-8f4e-960f611ebfd9" />

### Mobile:
**Community branch**
<img width="357" height="764" alt="image" src="https://github.com/user-attachments/assets/6b98a980-0ed8-478a-8e11-946824b41822" />
**Corporate branch**
<img width="360" height="768" alt="image" src="https://github.com/user-attachments/assets/ddcf4f4a-3b28-4205-9566-1e946ad5dc3c" />
### Desktop
<img width="998" height="777" alt="image" src="https://github.com/user-attachments/assets/3a84bad1-0c99-4fd0-aae2-5dad8c5bcce0" />



## Release Notes
Update Community Link page with the branch data


## Todo

- [ ] Added a release note above describing the change for the testers or added "NO CHANGELOG" label
- [ ] The changes are behind a feature flip
- [ ] Added type signatures for Sorbet and/or TypeScript


## Comments
### Comment by junjie-BEN
**File:** web/src/lib/theme/components/text.ts
**Line:** 46
To match `overline` in Figma design.

#### Code Context:
```
@@ -44,7 +44,7 @@ export const Text: ComponentSingleStyleConfig = {
     overline: {
       fontSize: 'xs',
       fontWeight: 'semibold',
-      letterSpacing: '0.06666667em', // 0.7px equivalent
+      letterSpacing: '0.0666666667em', // 0.8px equivalent
       textTransform: 'uppercase',
     },
   },
```

### Comment by ehne
**File:** web/src/lib/theme/components/text.ts
**Line:** 46
I don't believe this is correct. the text components should always match the things in the design system: https://www.figma.com/design/WsSKjMbi65TEM8fn08PKls/%F0%9F%8E%A8-Connect-Design-System?node-id=40000211-8862&t=2egvitb6WQttLBcx-0

#### Code Context:
```
@@ -44,7 +44,7 @@ export const Text: ComponentSingleStyleConfig = {
     overline: {
       fontSize: 'xs',
       fontWeight: 'semibold',
-      letterSpacing: '0.06666667em', // 0.7px equivalent
+      letterSpacing: '0.0666666667em', // 0.8px equivalent
       textTransform: 'uppercase',
     },
   },
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 57
We shouldn't be overriding the `fontWeight` of Text components as they should pull from our design system (in this case `heading1` is already semibold).

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/src/communityLink/hooks/useCurrentBranchQuery.ts
**Line:** 1
This isn't necessarily something for this PR, but  something more to think about and discuss further as a team for the sort of direction we want to go. Especially as we start to integrate react query more and more.

I personally tend to be more in favour of one file per hook that handles the query, because these sorts of "big collection" files tend to become quite unwieldy. For the same sort of reason for why feature folders are preferred rather than "folder-by-type" at the top-level. (not that i necessarily imagine that will be the case for the Community Link context)

For example, something like the following could be an alternative approach: 

`./hooks/useCurrentBranch.ts`:
```ts
...

export function useCurrentBranchQuery() {
  return useQuery<CurrentBranchResponse, APIError>({
    queryKey: ['communityLink', 'currentBranch'],
    queryFn: async () => request(`${apiRoot}/community_link/current_branch`, { method: 'GET' }),
  });
}
```

Though again, this is something to discuss with the team, as there are upsides and downsides to both approaches. Curious to hear your thoughts on the matter 

#### Code Context:
```
@@ -0,0 +1,9 @@
+import {useQuery} from 'react-query';
+import {CurrentBranchResponse, fetchCurrentBranch} from '../api';
+
+export function useCurrentBranchQuery() {
+  return useQuery<CurrentBranchResponse, APIError>({
+    queryKey: ['communityLink', 'currentBranch'],
+    queryFn: async () => fetchCurrentBranch(),
+  });
+}
```

### Comment by ehne
**File:** web/src/communityLink/queries.ts
**Line:** 13
suggestion: these types should probably live in the `api` file, as they're talking about responses from the API, rather than in the `queries` file

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/CommunityLinkIndex.test.tsx
**Line:** 26
Suggestion: You could use `jest.mocked` (https://jestjs.io/docs/mock-function-api#jestmockedsource-options) instead of type casting, for better type safety

```ts
jest.mocked(isNative).mockReturnValue(false);
```

#### Code Context:
```
@@ -0,0 +1,82 @@
+import React from 'react';
+import {screen} from '@testing-library/react';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {isNative} from 'lib/browsers';
+import {renderWithProviders} from 'support';
+import {CommunityLinkIndex} from './index';
+
+jest.mock('communityLink/hooks/useCurrentBranchQuery');
+jest.mock('lib/browsers');
+
+describe('CommunityLinkIndex', () => {
+  const communityBranch = {
+    name: 'Community Bank Beaconsfield District',
+    number: 123,
+    type: 'community' as const,
+  };
+
+  const corporateBranch = {
+    name: 'Bendigo Corporate Branch',
+    number: 456,
+    type: 'corporate' as const,
+  };
+
+  beforeEach(() => {
+    jest.clearAllMocks();
+    jest.mocked(isNative).mockReturnValue(false);
+  });
+
+  it('renders community branch messaging and link', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: communityBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('OVER $416M CONTRIBUTED')).toBeVisible();
+    expect(screen.getAllByText(communityBranch.name)).toHaveLength(2);
+    expect(screen.getByRole('link', {name: 'Learn about Community Banking'})).toHaveAttribute(
+      'href',
+      'https://www.bendigobank.com.au/community/community-bank/'
+    );
+    expect(screen.queryByRole('button', {name: 'Find and link a local branch'})).not.toBeInTheDocument();
+  });
+
+  it('renders non-community copy when branch type is corporate', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: corporateBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(
+      screen.getByText(
+        "Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive."
+      )
+    ).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows the find branch CTA when no branch is linked', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByRole('button', {name: 'Find and link a local branch'})).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows an indeterminate loader while loading', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isLoading: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(document.body).toHaveIndeterminateLoader();
+  });
+
+  it('shows the error message when the request fails', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isError: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('Something went wrong')).toBeVisible();
+  });
+});
```

### Comment by ehne
**File:** web/.loki/reference/chrome_iphone7_CommunityLink_Icons_Community_Link_Icons.png
**Line:** 1
Is the `InfoCircleIcon` correct? it looks like it's too small when compared to the other icons, which take up the full width of their containers.

Looking at the component, it might be missing the `viewbox` attribute?

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 37
nit: In Payment Safety Warning we used `maxWidth="xl"`, so maybe that might be the way to go instead of setting with an explicit pixel value. Something to double check with Rong

Also we shouldn't prefer not overriding the background colour of screen components as it could clash with whatever the background colour is set at global level

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by austnly
**File:** web/src/communityLink/components/BranchPanelContent/BranchPanelContent.stories.tsx
**Line:** 34
i don't think we need two different stories here - our loki setup automatically renders a story on different screen sizes (see the iphone7 and laptop reference images)
i think the only time we would do this is when the component itself needs to render differently (e.g. using a different prop or context like this [CardContainer one](https://github.com/ferocia/johanna-platform/blob/main/web/src/cards/containers/CardContainer/CardContainers.stories.tsx#L119-L123)

### Comment by ehne
**File:** web/src/communityLink/components/BranchPanelContent/BranchPanelContent.tsx
**Line:** 22
In the Loki images for these, the text and Icon are not center aligned with the full button, meaning that there's more space at the bottom of the button instead of at the top. I wonder if setting `align="center"` on this will fix that, or if there's a bit more weirdness because of some global style overrides.

### Comment by austnly
**File:** web/src/communityLink/components/BranchPanelContent/BranchPanelContent.tsx
**Line:** 22
we should avoid hacking around the padding of the outer container with a negative margin - if it's wrong then we should check with design if they are happy for us to update this design system component because it may be out of date

the risk with using a negative margin is that if we _do_ change the `EmptyPanelListItem` default padding in future, then this negative margin will potentially break

### Comment by austnly
**File:** web/src/communityLink/icons/index.ts
**Line:** 5
this isn't really an icon specific to community link - i believe we already have other info circle icons floating around like `<Icon name="info" />` in `web/src/components/InfoCallout/InfoCallout.tsx`. could use that?

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/CommunityLinkIndex.test.tsx
**Line:** 81
suggestion: check with design but thinking we should still show the default index page if there's an error? fail gracefully where possible

#### Code Context:
```
@@ -0,0 +1,82 @@
+import React from 'react';
+import {screen} from '@testing-library/react';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {isNative} from 'lib/browsers';
+import {renderWithProviders} from 'support';
+import {CommunityLinkIndex} from './index';
+
+jest.mock('communityLink/hooks/useCurrentBranchQuery');
+jest.mock('lib/browsers');
+
+describe('CommunityLinkIndex', () => {
+  const communityBranch = {
+    name: 'Community Bank Beaconsfield District',
+    number: 123,
+    type: 'community' as const,
+  };
+
+  const corporateBranch = {
+    name: 'Bendigo Corporate Branch',
+    number: 456,
+    type: 'corporate' as const,
+  };
+
+  beforeEach(() => {
+    jest.clearAllMocks();
+    jest.mocked(isNative).mockReturnValue(false);
+  });
+
+  it('renders community branch messaging and link', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: communityBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('OVER $416M CONTRIBUTED')).toBeVisible();
+    expect(screen.getAllByText(communityBranch.name)).toHaveLength(2);
+    expect(screen.getByRole('link', {name: 'Learn about Community Banking'})).toHaveAttribute(
+      'href',
+      'https://www.bendigobank.com.au/community/community-bank/'
+    );
+    expect(screen.queryByRole('button', {name: 'Find and link a local branch'})).not.toBeInTheDocument();
+  });
+
+  it('renders non-community copy when branch type is corporate', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: corporateBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(
+      screen.getByText(
+        "Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive."
+      )
+    ).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows the find branch CTA when no branch is linked', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByRole('button', {name: 'Find and link a local branch'})).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows an indeterminate loader while loading', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isLoading: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(document.body).toHaveIndeterminateLoader();
+  });
+
+  it('shows the error message when the request fails', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isError: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('Something went wrong')).toBeVisible();
+  });
+});
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 46
same as above, we should avoid negative margins unless absolutely necessary - there _is_ good reasoning to have it on this `Box` component here but can we avoid adding another `Stack` and just adjust this one if needed?
we also shouldn't use `rem` units except for values relating to font-size (see @levymetal's "What the frick is a pixel" lightning talk for a good explanation of why)

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 45
is there a reason why you used the hardcoded value `-0.7rem` here? usually we want to work with design system values, or otherwise values that are derived from known numbers (eg. element dimensions).

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 54
nit: avoid using `lineHeight`, favouring padding around the text (usually provided by a Stack with spacing set -- i think we want to move away from having margin and padding values set on each individual component, and instead move that up to a higher level `Stack` that takes care of it)

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 127
as above, we shouldn't use `rem` for non-font related sizes and avoid these negative margins if possibe

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 119
`containerStyles` should have a return type of `CSSObject`

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 131
Like above, i'm curious where these numbers come from as we tend to want to use values from our theme system

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by junjie-BEN
**File:** web/src/communityLink/icons/index.ts
**Line:** 5
Oh nice, can’t believe I missed that

### Comment by junjie-BEN
**File:** web/src/communityLink/screens/CommunityLinkIndex/CommunityLinkIndex.test.tsx
**Line:** 81
Yeah, confirmed with @rongsom https://ferocia.slack.com/archives/C08ET5W2QAZ/p1769055185317629?thread_ts=1768954334.274799&cid=C08ET5W2QAZ he was happy with the error handling.
If a customer already has a linked branch but the request fails, showing the default page might not be great. They could end up going through the "find & locate a branch" flow, which isn't ideal.

#### Code Context:
```
@@ -0,0 +1,82 @@
+import React from 'react';
+import {screen} from '@testing-library/react';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {isNative} from 'lib/browsers';
+import {renderWithProviders} from 'support';
+import {CommunityLinkIndex} from './index';
+
+jest.mock('communityLink/hooks/useCurrentBranchQuery');
+jest.mock('lib/browsers');
+
+describe('CommunityLinkIndex', () => {
+  const communityBranch = {
+    name: 'Community Bank Beaconsfield District',
+    number: 123,
+    type: 'community' as const,
+  };
+
+  const corporateBranch = {
+    name: 'Bendigo Corporate Branch',
+    number: 456,
+    type: 'corporate' as const,
+  };
+
+  beforeEach(() => {
+    jest.clearAllMocks();
+    jest.mocked(isNative).mockReturnValue(false);
+  });
+
+  it('renders community branch messaging and link', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: communityBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('OVER $416M CONTRIBUTED')).toBeVisible();
+    expect(screen.getAllByText(communityBranch.name)).toHaveLength(2);
+    expect(screen.getByRole('link', {name: 'Learn about Community Banking'})).toHaveAttribute(
+      'href',
+      'https://www.bendigobank.com.au/community/community-bank/'
+    );
+    expect(screen.queryByRole('button', {name: 'Find and link a local branch'})).not.toBeInTheDocument();
+  });
+
+  it('renders non-community copy when branch type is corporate', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: corporateBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(
+      screen.getByText(
+        "Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive."
+      )
+    ).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows the find branch CTA when no branch is linked', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByRole('button', {name: 'Find and link a local branch'})).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows an indeterminate loader while loading', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isLoading: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(document.body).toHaveIndeterminateLoader();
+  });
+
+  it('shows the error message when the request fails', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isError: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('Something went wrong')).toBeVisible();
+  });
+});
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/CommunityLinkIndex.test.tsx
**Line:** 81
the find & locate branch button should only show if the customer is eligible (we'll be calling an eligibility API for this one)
but all good, happy with an error page if @rongsom is 🤙 

#### Code Context:
```
@@ -0,0 +1,82 @@
+import React from 'react';
+import {screen} from '@testing-library/react';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {isNative} from 'lib/browsers';
+import {renderWithProviders} from 'support';
+import {CommunityLinkIndex} from './index';
+
+jest.mock('communityLink/hooks/useCurrentBranchQuery');
+jest.mock('lib/browsers');
+
+describe('CommunityLinkIndex', () => {
+  const communityBranch = {
+    name: 'Community Bank Beaconsfield District',
+    number: 123,
+    type: 'community' as const,
+  };
+
+  const corporateBranch = {
+    name: 'Bendigo Corporate Branch',
+    number: 456,
+    type: 'corporate' as const,
+  };
+
+  beforeEach(() => {
+    jest.clearAllMocks();
+    jest.mocked(isNative).mockReturnValue(false);
+  });
+
+  it('renders community branch messaging and link', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: communityBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('OVER $416M CONTRIBUTED')).toBeVisible();
+    expect(screen.getAllByText(communityBranch.name)).toHaveLength(2);
+    expect(screen.getByRole('link', {name: 'Learn about Community Banking'})).toHaveAttribute(
+      'href',
+      'https://www.bendigobank.com.au/community/community-bank/'
+    );
+    expect(screen.queryByRole('button', {name: 'Find and link a local branch'})).not.toBeInTheDocument();
+  });
+
+  it('renders non-community copy when branch type is corporate', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: corporateBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(
+      screen.getByText(
+        "Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive."
+      )
+    ).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows the find branch CTA when no branch is linked', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByRole('button', {name: 'Find and link a local branch'})).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows an indeterminate loader while loading', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isLoading: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(document.body).toHaveIndeterminateLoader();
+  });
+
+  it('shows the error message when the request fails', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isError: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('Something went wrong')).toBeVisible();
+  });
+});
```

### Comment by ehne
**File:** web/src/communityLink/components/BranchPanelContent/BranchPanelContent.stories.tsx
**Line:** 1
suggestion: i tend to like having stories have the bare-minimum amount of extra components in order for the component being demoed to render (eg. a max width box, or a stack with some labels). I wonder if having to wrap with these custom-styled stacks indicates that they should be brought out into their own component (or moved within the BranchPanelContent component).

Storybook stories will be rendered into images for use with visual regression testing, so anything extra that is added to the story will impact how it looks in terms of those tests (and if we change the actual component source, then it mightn't show up in Loki tests).

### Comment by ehne
**File:** web/src/components/Icon/Icon.stories.tsx
**Line:** 44
suggestion: probably shouldn't change the name of this story in this PR, as it creates a lot of noise in Loki. might be advisable to move it to a separate PR

### Comment by ehne
**File:** web/src/communityLink/api.ts
**Line:** 14
suggestion: could this function have a return type of `Promise<CurrentBranchResponse>`?

#### Code Context:
```
@@ -0,0 +1,20 @@
+import {apiRoot} from 'api/apiRoot';
+import request from 'api/request';
+
+export type BranchType = 'community' | 'corporate';
+
+export type Branch = {
+  name: string;
+  number: number;
+  type: BranchType;
+};
+
+export type CurrentBranchResponse = {
+  branch?: Branch;
+};
+
+export function fetchCurrentBranch(): Promise<CurrentBranchResponse> {
+  return request(`${apiRoot}/community_link/current_branch`, {
+    method: 'GET',
+  });
+}
```

### Comment by ehne
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 123
nice explanation of these! i think i'd still really like this stuff to be non-magic numbers, or consolidated with the other `offsetPaddingStyles` thing you've got going. 

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by junjie-BEN
**File:** web/src/components/Icon/Icon.stories.tsx
**Line:** 44
yeah, definitely will do this kind of change in a separate one.

### Comment by austnly
**File:** web/.loki/reference/chrome_iphone7_Components_Icon_All_Icons.png
**Line:** 1
do we know why there's a diff on these images?

### Comment by austnly
**File:** web/src/communityLink/components/BranchPanel/BranchPanel.tsx
**Line:** 19
looks like the spacing between text and chevron on figma is `16px`, so i think this would actually translate to `gap={2}` here since the gap gets applied on both sides of the `Spacer` component

#### Code Context:
```
@@ -0,0 +1,32 @@
+import React, {forwardRef} from 'react';
+import {HStack, Spacer, Stack, Text} from '@chakra-ui/react';
+import Icon from 'components/Icon';
+import {EmptyPanelListItem, PanelList} from 'components/PanelList';
+
+type BranchPanelProps = {
+  onShowBranchDetails: () => void;
+  branchName: string;
+};
+
+export const BranchPanel = forwardRef<HTMLDivElement, BranchPanelProps>(({onShowBranchDetails, branchName}, ref) => {
+  return (
+    <Stack spacing={4} ref={ref}>
+      <Text variant="overline" color="bg.default" lineHeight={3}>
+        LINKED BRANCH
+      </Text>
+      <PanelList>
+        <EmptyPanelListItem onClick={onShowBranchDetails}>
+          <HStack gap={2} pointerEvents="none">
+            <Text color="fg.primary" variant="body1.semibold">
+              {branchName}
+            </Text>
+            <Spacer />
+            <Icon name="chevron-right" />
+          </HStack>
+        </EmptyPanelListItem>
+      </PanelList>
+    </Stack>
+  );
+});
+
+BranchPanel.displayName = 'BranchPanel';
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 127
i think we might've discussed this as an option that might(?) work on friday, but did you have a go at applying the background color to the `ImageCarousel` on native instead of extending this background by magic numbers? would love to avoid these if possible

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by ehne
**File:** web/.loki/reference/chrome_iphone7_Components_Icon_All_Icons.png
**Line:** 1
Yeah the story was renamed from `Components/Legacy/Icon` to `Components/Icon` 

https://github.com/ferocia/johanna-platform/pull/18808#discussion_r2734696209

### Comment by junjie-BEN
**File:** web/.loki/reference/chrome_iphone7_Components_Icon_All_Icons.png
**Line:** 1
I updated the storybooks titles, from `Legacy/icon` to `icon` so new images are generated in a different folder.

### Comment by junjie-BEN
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 127
the background here isn’t a solid color; it’s actually a linear gradient.
<img width="920" height="459" alt="image" src="https://github.com/user-attachments/assets/5160685f-1843-48cd-85a5-1a437f71c330" />
so we are not able to set the background color for `ImageCarousel` separately.



#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 127
wonder if we could instead compute the height of the linked branch component + half the height of the image carousel and set the background gradient height that way?

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by junjie-BEN
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 127
Good idea, I have a new implementation, please have a look.

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by austnly
**File:** web/src/communityLink/screens/CommunityLinkIndex/index.tsx
**Line:** 51
suggestion (non-blocking): this nested ternary is an antipattern and makes it difficult to reason about this component.

looking at the rest of this component which has a bunch of conditionally rendered components, i think the best way to improve this _overall_ would be to actually just to compose a few different variations of the screen and render them like:
```
{ currentBranch ? <LinkedBranchScreen currentBranch={currentBranch} /> : <GenericLandingScreen /> }
```

though I think it's fine for the `LinkedBranchScreen` or whatever you wanna call it to use ternaries for `isCommunityBranch` since that is essentially just swapping out content and is only 1 level deep

#### Code Context:
```
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### Comment by austnly
**File:** web/src/communityLink/components/ImageCarousel/ImageCarousel.tsx
**Line:** 23
if we pass in a ref to the component, we should use it here instead of `parentRef` otherwise `imageWidth` will be incorrectly measured

#### Code Context:
```
@@ -10,7 +10,7 @@ import image5 from './images/image5.jpg';
 import image6 from './images/image6.jpg';
 import image7 from './images/image7.jpg';
 
-const HEIGHT = 100;
+export const HEIGHT = 100;
 
 const images = [image1, image2, image3, image4, image5, image6, image7];
 
```

### Comment by austnly
**File:** web/src/communityLink/components/MobileHeader/MobileHeader.tsx
**Line:** 29
suggestion (non-blocking): i suspect you might be able to simplify this to avoid having to use state or `useLayoutEffect` by using the `useDimension` hook from Chakra, similar to `ImageCarousel` [here](https://github.com/ferocia/johanna-platform/blob/ebfad64072633f33701c6993fee6d19cdb5e72da/web/src/communityLink/components/ImageCarousel/ImageCarousel.tsx#L23)


```suggestion
  const branchPanelRef = useRef<HTMLDivElement>(null);
  const imageCarouselRef = useRef<HTMLDivElement>(null);
  const branchPanelPadding = 6;
  const branchPanelDimensions = useDimensions(branchPanelRef);
  const imageCarousalDimensions = useDimensions(imageCarouselRef);

  const branchPanelHeight = branchPanelDimensions?.borderBox.height || 100; // whatever default makes sense?
  const imageCarouselHeight = imageCarousalDimensions?.borderBox.height || 100;
```

#### Code Context:
```
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

### Comment by austnly
**File:** web/src/communityLink/components/MobileHeader/MobileHeader.tsx
**Line:** 46
according to AI this might also work, which avoids the issue of this breaking if we ever change our scale:

`rem.replace('rem', '') * parseFloat(getComputedStyle(document.documentElement).fontSize));`

but maybe @ehne has other suggestions?

#### Code Context:
```
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

### Comment by austnly
**File:** web/src/communityLink/components/MobileHeader/MobileHeader.tsx
**Line:** 46
@ehne just told me we can do this way more nicely without hacking conversions ourselves by using [CSS's `calc()` function](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/calc), which will add `rem` to `px` directly 👀 

#### Code Context:
```
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

### Comment by ehne
**File:** web/.loki/reference/chrome_iphone7_Components_Icon_All_Icons.png
**Line:** 1
If possible could you please fix up these change component icon stories to be in a seperate branch, otherwise they'll make this PR noisy

### Comment by junjie-BEN
**File:** web/src/communityLink/components/MobileHeader/MobileHeader.tsx
**Line:** 29
`useLayoutEffect` has a slight difference from `useDimensions`, it blocks the UI painting, until it got the value. So UI  won't render twice. `useDimensions` do render twice.
<img width="363" height="251" alt="image" src="https://github.com/user-attachments/assets/ef1c0f25-373f-4002-87d5-3d6e67120a0e" />
As per the offical doc about `useLayoutEffect`, it can hurt performance, I think the reason is the painting blocking.
<img width="923" height="187" alt="image" src="https://github.com/user-attachments/assets/daa9db39-e447-4e0d-b4b5-692be0f158b9" />
From the performance perspective, blocking UI painting vs double rendering, tbh, I am not sure which one is preferable. I just leave it as what it is, thought?

BTW, given ImageCarousal has a const height, to avoid make the component more complex, and just read it directly, so now the logic here looks a little bit better.



#### Code Context:
```
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

### Comment by junjie-BEN
**File:** web/.loki/reference/chrome_iphone7_CommunityLink_Icons_Community_Link_Icons.png
**Line:** 1
It's very strange that the only difference is the border color, can't find anything about config it, how did it happen? 

### Comment by austnly
**File:** web/src/communityLink/components/BankingImpactHeading/BankingImpactHeading.stories.tsx
**Line:** 1
i don't think we gain anything from having all these additional component-level stories - i'd limit it to probably just the mobile and desktop screens themselves, rather than for every feature-level component. otherwise we are adding a lot of additional overhead for not really any benefit - if we happen to have a visual regression in future, the story for the screen should pick it up anyway.
it's a little different for shared (e.g. design system) components that are used across many features, where it does cover us against unexpected regressions in multiple parts of the app.
thanks @levymetal for explaining this reasoning to me

#### Code Context:
```
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BankingImpactHeading} from './BankingImpactHeading';
+
+export default {
+  title: 'CommunityLink/BankingImpactHeading',
+};
+
+export const bankingImpactHeading = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <BankingImpactHeading />
+  </Stack>
+);
```

### Comment by austnly
**File:** web/src/communityLink/components/MobileHeader/MobileHeader.tsx
**Line:** 29
i have a feeling the performance effect of both is pretty negligible (but can't say i'm 100% sure), but i'd check in the simulator just to confirm. if there's no noticeable difference, i'd favour simplicity in the code with the double render over making the code more complicated just to save us a single render

#### Code Context:
```
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

## Changed Files
### web/src/communityLink/api.test.ts
```diff
@@ -0,0 +1,17 @@
+import request from 'api/request';
+import * as api from './api';
+
+jest.mock('api/request');
+
+describe('api', () => {
+  describe('communityLink', () => {
+    describe('fetchCurrentBranch()', () => {
+      it('should make a request to the correct URI', () => {
+        api.fetchCurrentBranch();
+        expect(request).toHaveBeenCalledWith('/api/community_link/current_branch', {
+          method: 'GET',
+        });
+      });
+    });
+  });
+});
```

### web/src/communityLink/api.ts
```diff
@@ -0,0 +1,20 @@
+import {apiRoot} from 'api/apiRoot';
+import request from 'api/request';
+
+export type BranchType = 'community' | 'corporate';
+
+export type Branch = {
+  name: string;
+  number: number;
+  type: BranchType;
+};
+
+export type CurrentBranchResponse = {
+  branch?: Branch;
+};
+
+export function fetchCurrentBranch(): Promise<CurrentBranchResponse> {
+  return request(`${apiRoot}/community_link/current_branch`, {
+    method: 'GET',
+  });
+}
```

### web/src/communityLink/components/BankingImpactHeading/BankingImpactHeading.stories.tsx
```diff
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BankingImpactHeading} from './BankingImpactHeading';
+
+export default {
+  title: 'CommunityLink/BankingImpactHeading',
+};
+
+export const bankingImpactHeading = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <BankingImpactHeading />
+  </Stack>
+);
```

### web/src/communityLink/components/BankingImpactHeading/BankingImpactHeading.tsx
```diff
@@ -0,0 +1,10 @@
+import React from 'react';
+import {Heading} from '@chakra-ui/react';
+
+export const BankingImpactHeading = () => {
+  return (
+    <Heading variant="heading1" sx={{textWrap: 'balance'}}>
+      Your banking is making a difference
+    </Heading>
+  );
+};
```

### web/src/communityLink/components/BankingImpactHeading/index.ts
```diff
@@ -0,0 +1 @@
+export {BankingImpactHeading} from './BankingImpactHeading';
```

### web/src/communityLink/components/BranchLinkedContent/BranchLinkedContent.stories.tsx
```diff
@@ -0,0 +1,19 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from './BranchLinkedContent';
+
+export default {
+  title: 'CommunityLink/BranchLinkedContent',
+};
+
+export const communityBranch = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <BranchLinkedContent name="Community Bank Beaconsfield District" type="community" />
+  </Stack>
+);
+
+export const corporateBranch = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <BranchLinkedContent name="Corporate Branch Melbourne" type="corporate" />
+  </Stack>
+);
```

### web/src/communityLink/components/BranchLinkedContent/BranchLinkedContent.tsx
```diff
@@ -0,0 +1,84 @@
+import React from 'react';
+import {Stack, Text, HStack} from '@chakra-ui/react';
+import {BranchType} from 'communityLink/api';
+import {BankingImpactHeading} from 'communityLink/components/BankingImpactHeading';
+import {MobileHeader} from 'communityLink/components/MobileHeader/MobileHeader';
+import {NonCommunityBranchMessage} from 'communityLink/components/NonCommunityBranchMessage';
+import {WebHeader} from 'communityLink/components/WebHeader';
+import {fullScreenWidthStyles} from 'communityLink/utils';
+import {useTheme} from 'hooks/useTheme';
+import {isNative} from 'lib/browsers/browsers';
+import Icon from 'components/Icon';
+import {TextLink} from 'components/TextLink';
+
+type BranchLinkedContentProps = {
+  name: string;
+  type: BranchType;
+};
+
+export const BranchLinkedContent = ({name, type}: BranchLinkedContentProps) => {
+  const {colors} = useTheme();
+
+  const isCommunityBranch = type === 'community';
+
+  const showBranchDetails = () => {
+    // TODO: go to branch details screen
+  };
+
+  return (
+    <>
+      <Stack spacing={6} {...fullScreenWidthStyles}>
+        {isNative() ? (
+          <MobileHeader branchName={name} onShowBranchDetails={showBranchDetails} />
+        ) : (
+          <WebHeader branchName={name} onShowBranchDetails={showBranchDetails} />
+        )}
+      </Stack>
+
+      {isCommunityBranch ? (
+        <>
+          <Stack spacing={2} {...headingStyles}>
+            <Text variant="overline" color="brand.primary">
+              OVER $416M CONTRIBUTED
+            </Text>
+            <BankingImpactHeading />
+          </Stack>
+          <Stack padding={6} rounded="md" spacing={4} background="bg.default" textAlign="left">
+            <Text variant="body1.regular" color="fg.secondary">
+              You're linked to the{' '}
+              <Text as="span" variant="body1.medium">
+                {name}
+              </Text>{' '}
+              branch.
+            </Text>
+            <Text variant="body1.regular" color="fg.secondary">
+              Your everyday banking now helps generate contributions for local projects and initiatives.
+            </Text>
+            <HStack spacing={1}>
+              <Icon name="info" color={colors.accent.foreground} />
+              <TextLink
+                variant="body2.semibold"
+                color="accent.foreground"
+                cursor="pointer"
+                isExternal
+                to="https://www.bendigobank.com.au/community/community-bank/"
+              >
+                Learn about Community Banking
+              </TextLink>
+            </HStack>
+          </Stack>
+        </>
+      ) : (
+        <Stack spacing={4} {...headingStyles}>
+          <BankingImpactHeading />
+          <NonCommunityBranchMessage />
+        </Stack>
+      )}
+    </>
+  );
+};
+
+const headingStyles = {
+  textAlign: 'center' as const,
+  padding: 2,
+};
```

### web/src/communityLink/components/BranchLinkedContent/index.ts
```diff
@@ -0,0 +1 @@
+export {BranchLinkedContent} from './BranchLinkedContent';
```

### web/src/communityLink/components/BranchPanel/BranchPanel.stories.tsx
```diff
@@ -0,0 +1,10 @@
+import React from 'react';
+import {BranchPanel} from './BranchPanel';
+
+export default {
+  title: 'CommunityLink/BranchPanel',
+};
+
+export const branchPanel = () => (
+  <BranchPanel onShowBranchDetails={() => {}} branchName="Community Bank Beaconsfield District" />
+);
```

### web/src/communityLink/components/BranchPanel/BranchPanel.tsx
```diff
@@ -0,0 +1,32 @@
+import React, {forwardRef} from 'react';
+import {HStack, Spacer, Stack, Text} from '@chakra-ui/react';
+import Icon from 'components/Icon';
+import {EmptyPanelListItem, PanelList} from 'components/PanelList';
+
+type BranchPanelProps = {
+  onShowBranchDetails: () => void;
+  branchName: string;
+};
+
+export const BranchPanel = forwardRef<HTMLDivElement, BranchPanelProps>(({onShowBranchDetails, branchName}, ref) => {
+  return (
+    <Stack spacing={4} ref={ref}>
+      <Text variant="overline" color="bg.default" lineHeight={3}>
+        LINKED BRANCH
+      </Text>
+      <PanelList>
+        <EmptyPanelListItem onClick={onShowBranchDetails}>
+          <HStack gap={2} pointerEvents="none">
+            <Text color="fg.primary" variant="body1.semibold">
+              {branchName}
+            </Text>
+            <Spacer />
+            <Icon name="chevron-right" />
+          </HStack>
+        </EmptyPanelListItem>
+      </PanelList>
+    </Stack>
+  );
+});
+
+BranchPanel.displayName = 'BranchPanel';
```

### web/src/communityLink/components/BranchPanel/index.tsx
```diff
@@ -0,0 +1 @@
+export {BranchPanel} from './BranchPanel';
```

### web/src/communityLink/components/GenericLandingContent/GenericLandingContent.stories.tsx
```diff
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {GenericLandingContent} from './GenericLandingContent';
+
+export default {
+  title: 'CommunityLink/GenericLandingContent',
+};
+
+export const genericLandingContent = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <GenericLandingContent />
+  </Stack>
+);
```

### web/src/communityLink/components/GenericLandingContent/GenericLandingContent.tsx
```diff
@@ -0,0 +1,37 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BankingImpactHeading} from 'communityLink/components/BankingImpactHeading';
+import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {NonCommunityBranchMessage} from 'communityLink/components/NonCommunityBranchMessage';
+import {fullScreenWidthStyles} from 'communityLink/utils';
+import {isNative} from 'lib/browsers/browsers';
+import {Button} from 'components/Button';
+
+export const GenericLandingContent = () => {
+  const handleFindBranch = () => {
+    // TODO: initiate self-service re-domiciling
+  };
+
+  return (
+    <>
+      <Stack marginTop={isNative() ? 6 : 0} {...fullScreenWidthStyles}>
+        <ImageCarousel />
+      </Stack>
+      <Stack spacing={4} textAlign="center" padding={2}>
+        <BankingImpactHeading />
+        <NonCommunityBranchMessage />
+      </Stack>
+      <Stack padding={2}>
+        <Button
+          variant="primary"
+          width="100%"
+          biocatchId=""
+          aria-label="Find and link a local branch"
+          onClick={handleFindBranch}
+        >
+          Find & link a local branch
+        </Button>
+      </Stack>
+    </>
+  );
+};
```

### web/src/communityLink/components/GenericLandingContent/index.ts
```diff
@@ -0,0 +1 @@
+export {GenericLandingContent} from './GenericLandingContent';
```

### web/src/communityLink/components/ImageCarousel/ImageCarousel.tsx
```diff
@@ -10,7 +10,7 @@ import image5 from './images/image5.jpg';
 import image6 from './images/image6.jpg';
 import image7 from './images/image7.jpg';
 
-const HEIGHT = 100;
+export const HEIGHT = 100;
 
 const images = [image1, image2, image3, image4, image5, image6, image7];
 
```

### web/src/communityLink/components/MobileHeader/MobileHeader.stories.tsx
```diff
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {MobileHeader} from './MobileHeader';
+
+export default {
+  title: 'CommunityLink/MobileHeader',
+};
+
+export const mobileHeader = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <MobileHeader branchName="Community Bank Beaconsfield District" onShowBranchDetails={() => {}} />
+  </Stack>
+);
```

### web/src/communityLink/components/MobileHeader/MobileHeader.tsx
```diff
@@ -0,0 +1,48 @@
+import React, {useLayoutEffect, useRef, useState} from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel, HEIGHT as IMAGE_CAROUSEL_HEIGHT} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {spacing} from 'lib/theme/config/spacing';
+
+type MobileHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+export const MobileHeader = ({branchName, onShowBranchDetails}: MobileHeaderProps) => {
+  const [branchPanelHeight, setBranchPanelHeight] = useState(0);
+  const branchPanelRef = useRef<HTMLDivElement>(null);
+  const branchPanelPadding = 6;
+
+  useLayoutEffect(() => {
+    if (branchPanelRef.current) {
+      setBranchPanelHeight(branchPanelRef.current.getBoundingClientRect().height);
+    }
+  }, [branchName]);
+
+  return (
+    <Stack {...styles(branchPanelPadding, branchPanelHeight)}>
+      <Stack padding={branchPanelPadding}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} ref={branchPanelRef} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = (padding: number, branchPanelHeight: number) => {
+  const spacingValue = spacing.space[2]; // 0.8rem
+  const paddingValue = spacing.space[padding * 2]; // 4.8rem
+
+  //   paddingTop + paddingBottom + branchPanelHeight + spacing + half of imageCarouselHeight
+  const heightIncludingHalfImageCarousel = `calc(${paddingValue} + ${branchPanelHeight}px + ${spacingValue} + ${
+    IMAGE_CAROUSEL_HEIGHT / 2
+  }px)`;
+
+  return {
+    bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+    bgRepeat: 'no-repeat',
+    backgroundSize: `100% ${heightIncludingHalfImageCarousel}`,
+    spacing: spacingValue,
+  };
+};
```

### web/src/communityLink/components/MobileHeader/index.ts
```diff
@@ -0,0 +1 @@
+export {MobileHeader} from './MobileHeader';
```

### web/src/communityLink/components/NonCommunityBranchMessage/NonCommunityBranchMessage.stories.tsx
```diff
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {NonCommunityBranchMessage} from './NonCommunityBranchMessage';
+
+export default {
+  title: 'CommunityLink/NonCommunityBranchMessage',
+};
+
+export const nonCommunityBranchMessage = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <NonCommunityBranchMessage />
+  </Stack>
+);
```

### web/src/communityLink/components/NonCommunityBranchMessage/NonCommunityBranchMessage.tsx
```diff
@@ -0,0 +1,10 @@
+import React from 'react';
+import {Text} from '@chakra-ui/react';
+
+export const NonCommunityBranchMessage = () => {
+  return (
+    <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
+      Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
+    </Text>
+  );
+};
```

### web/src/communityLink/components/NonCommunityBranchMessage/index.ts
```diff
@@ -0,0 +1 @@
+export {NonCommunityBranchMessage} from './NonCommunityBranchMessage';
```

### web/src/communityLink/components/WebHeader/WebHeader.stories.tsx
```diff
@@ -0,0 +1,13 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {WebHeader} from './WebHeader';
+
+export default {
+  title: 'CommunityLink/WebHeader',
+};
+
+export const webHeader = () => (
+  <Stack width="full" marginX="auto" maxWidth="xl">
+    <WebHeader branchName="Community Bank Beaconsfield District" onShowBranchDetails={() => {}} />
+  </Stack>
+);
```

### web/src/communityLink/components/WebHeader/WebHeader.tsx
```diff
@@ -0,0 +1,27 @@
+import React from 'react';
+import {Stack} from '@chakra-ui/react';
+import {BranchPanel} from 'communityLink/components/BranchPanel';
+import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+
+type WebHeaderProps = {
+  branchName: string;
+  onShowBranchDetails: () => void;
+};
+
+// This component is not just for desktop, is also for all non-native, tablet browsers is included.
+export const WebHeader = ({branchName, onShowBranchDetails}: WebHeaderProps) => {
+  return (
+    <Stack spacing={6}>
+      <Stack padding={6} {...styles}>
+        <BranchPanel onShowBranchDetails={onShowBranchDetails} branchName={branchName} />
+      </Stack>
+      <ImageCarousel />
+    </Stack>
+  );
+};
+
+const styles = {
+  bgGradient: 'linear(brand.gradientStart, brand.gradientEnd)',
+  spacing: 4,
+  rounded: 'md',
+};
```

### web/src/communityLink/components/WebHeader/index.ts
```diff
@@ -0,0 +1 @@
+export {WebHeader} from './WebHeader';
```

### web/src/communityLink/hooks/useCurrentBranchQuery.test.ts
```diff
@@ -0,0 +1,31 @@
+import {renderHookWithProviders as renderHook} from 'support';
+import * as api from '../api';
+import {useCurrentBranchQuery} from './useCurrentBranchQuery';
+
+jest.mock('./../api');
+
+describe('useCurrentBranchQuery', () => {
+  const communityBranch = {
+    branch: {
+      name: 'Community Bank Beaconsfield District',
+      number: 123,
+      type: 'community' as const,
+    },
+  };
+
+  beforeEach(() => {
+    (api.fetchCurrentBranch as jest.Mock).mockResolvedValue(communityBranch);
+  });
+
+  it('is successful', async () => {
+    const {result, waitFor} = renderHook(() => useCurrentBranchQuery());
+
+    expect(result.current.data).toBeUndefined();
+
+    await waitFor(() => result.current.isSuccess);
+
+    expect(result.current.isSuccess).toBe(true);
+    expect(api.fetchCurrentBranch).toHaveBeenCalled();
+    expect(result.current.data).toEqual(communityBranch);
+  });
+});
```

### web/src/communityLink/hooks/useCurrentBranchQuery.ts
```diff
@@ -0,0 +1,9 @@
+import {useQuery} from 'react-query';
+import {CurrentBranchResponse, fetchCurrentBranch} from '../api';
+
+export function useCurrentBranchQuery() {
+  return useQuery<CurrentBranchResponse, APIError>({
+    queryKey: ['communityLink', 'currentBranch'],
+    queryFn: async () => fetchCurrentBranch(),
+  });
+}
```

### web/src/communityLink/icons/CommunityBankingModelIcon.tsx
```diff
@@ -10,107 +10,107 @@ export const CommunityBankingModelIcon = () => {
         <path
           d="M2.4259 27.616C2.4259 28.7035 2.8579 29.7464 3.62687 30.5154C4.39583 31.2843 5.43877 31.7163 6.52625 31.7163C7.61373 31.7163 8.65667 31.2843 9.42563 30.5154C10.1946 29.7464 10.6266 28.7035 10.6266 27.616C10.6266 26.5285 10.1946 25.4856 9.42563 24.7166C8.65667 23.9476 7.61373 23.5156 6.52625 23.5156C5.43877 23.5156 4.39583 23.9476 3.62687 24.7166C2.8579 25.4856 2.4259 26.5285 2.4259 27.616Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M29.3717 27.616C29.3717 28.1544 29.4778 28.6876 29.6838 29.1851C29.8899 29.6826 30.1919 30.1346 30.5727 30.5154C30.9534 30.8961 31.4054 31.1981 31.9029 31.4042C32.4004 31.6103 32.9336 31.7163 33.4721 31.7163C34.0105 31.7163 34.5437 31.6103 35.0412 31.4042C35.5387 31.1981 35.9907 30.8961 36.3714 30.5154C36.7522 30.1346 37.0542 29.6826 37.2603 29.1851C37.4663 28.6876 37.5724 28.1544 37.5724 27.616C37.5724 27.0775 37.4663 26.5443 37.2603 26.0468C37.0542 25.5494 36.7522 25.0973 36.3714 24.7166C35.9907 24.3358 35.5387 24.0338 35.0412 23.8277C34.5437 23.6217 34.0105 23.5156 33.4721 23.5156C32.9336 23.5156 32.4004 23.6217 31.9029 23.8277C31.4054 24.0338 30.9534 24.3358 30.5727 24.7166C30.1919 25.0973 29.8899 25.5494 29.6838 26.0468C29.4778 26.5443 29.3717 27.0775 29.3717 27.616Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M15.9 27.616C15.9 28.1544 16.0061 28.6876 16.2121 29.1851C16.4182 29.6826 16.7202 30.1346 17.101 30.5154C17.4817 30.8961 17.9338 31.1981 18.4312 31.4042C18.9287 31.6103 19.4619 31.7163 20.0004 31.7163C20.5388 31.7163 21.072 31.6103 21.5695 31.4042C22.067 31.1981 22.519 30.8961 22.8998 30.5154C23.2805 30.1346 23.5825 29.6826 23.7886 29.1851C23.9947 28.6876 24.1007 28.1544 24.1007 27.616C24.1007 27.0775 23.9947 26.5443 23.7886 26.0468C23.5825 25.5494 23.2805 25.0973 22.8998 24.7166C22.519 24.3358 22.067 24.0338 21.5695 23.8277C21.072 23.6217 20.5388 23.5156 20.0004 23.5156C19.4619 23.5156 18.9287 23.6217 18.4312 23.8277C17.9338 24.0338 17.4817 24.3358 17.101 24.7166C16.7202 25.0973 16.4182 25.5494 16.2121 26.0468C16.0061 26.5443 15.9 27.0775 15.9 27.616Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M13.2633 37.573C12.8841 36.5435 12.2734 35.6149 11.4784 34.8588C10.6834 34.1027 9.72527 33.5394 8.67802 33.2123C7.63077 32.8852 6.52237 32.8031 5.43835 32.9723C4.35432 33.1415 3.32367 33.5574 2.4259 34.1881"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M26.735 37.5731C27.114 36.5436 27.7245 35.615 28.5194 34.8589C29.3143 34.1028 30.2722 33.5394 31.3194 33.2123C32.3665 32.8852 33.4748 32.8031 34.5587 32.9723C35.6427 33.1415 36.6732 33.5575 37.5708 34.1881"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M26.7374 37.5737C26.2273 36.198 25.3083 35.0115 24.1039 34.1736C22.8996 33.3357 21.4675 32.8866 20.0004 32.8866C18.5332 32.8866 17.1012 33.3357 15.8968 34.1736C14.6924 35.0115 13.7734 36.198 13.2633 37.5737"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M23.5156 18.8276C23.5156 18.8276 24.6872 12.97 29.3733 11.7985"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M32.8857 10.6266H37.5719"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M35.2295 8.28528V12.9714"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M16.4842 18.8276C16.4842 18.8276 15.3127 12.97 10.6266 11.7985"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M7.11201 10.6266H2.4259"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M4.76965 8.28528V12.9714"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M17.6562 4.76965H22.3424"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M20 2.4259V7.11201"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M20 18.8276V11.7985"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
       </svg>
     </i>
```

### web/src/communityLink/icons/CommunityEnterpriseFoundationIcon.tsx
```diff
@@ -10,51 +10,51 @@ export const CommunityEnterpriseFoundationIcon = () => {
         <path
           d="M1.25 24.0398V38.6838"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M11.0127 31.3624H17.1144"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M1.25 36.245H28.0973C28.0973 34.9504 27.583 33.7088 26.6676 32.7933C25.7522 31.8779 24.5106 31.3636 23.216 31.3636H17.1143C17.1143 30.069 16.6001 28.8274 15.6846 27.912C14.7692 26.9966 13.5276 26.4823 12.233 26.4823H1.25"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M33.5678 7.41201L30.9717 5.94026C30.5668 5.70366 30.0916 5.61696 29.6292 5.69529C29.1668 5.77362 28.7466 6.01199 28.4421 6.36873C28.1376 6.72548 27.9683 7.17791 27.9636 7.64688C27.9591 8.11592 28.1195 8.57159 28.4168 8.93426L30.4873 11.5146C30.7846 11.8772 30.9451 12.333 30.9405 12.802C30.9358 13.2709 30.7665 13.7233 30.462 14.0801C30.1575 14.4368 29.7375 14.6753 29.2749 14.7535C28.8125 14.8319 28.3373 14.7452 27.9324 14.5086L25.3363 13.0368"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M31.6194 6.30862L32.1713 5.33508"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M26.6534 15.0703L27.2053 14.0968"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M38.3652 10.2027C38.3652 5.25827 34.3569 1.25 29.4125 1.25C24.468 1.25 20.4597 5.25827 20.4597 10.2027C20.4597 15.1471 24.468 19.1554 29.4125 19.1554C34.3569 19.1554 38.3652 15.1471 38.3652 10.2027Z"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
       </svg>
     </i>
```

### web/src/communityLink/icons/ScholarshipsIcon.tsx
```diff
@@ -10,51 +10,51 @@ export const ScholarshipsIcon = () => {
         <path
           d="M19.9997 20.9519C19.3191 19.3234 18.1836 17.9254 16.7293 16.9254C15.2749 15.9253 13.5632 15.3655 11.799 15.3129C9.50357 15.2949 7.28138 16.1199 5.55386 17.6315C3.82633 19.1431 2.71362 21.2361 2.42676 23.5136"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M6.51941 7.69106C6.51941 9.09132 7.07566 10.4342 8.06579 11.4244C9.05593 12.4145 10.3988 12.9707 11.7991 12.9707C13.1994 12.9707 14.5423 12.4145 15.5324 11.4244C16.5225 10.4342 17.0788 9.09132 17.0788 7.69106C17.0788 6.2908 16.5225 4.94789 15.5324 3.95776C14.5423 2.96763 13.1994 2.41138 11.7991 2.41138C10.3988 2.41138 9.05593 2.96763 8.06579 3.95776C7.07566 4.94789 6.51941 6.2908 6.51941 7.69106Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M22.9207 6.51966C22.9207 7.60921 23.3535 8.65413 24.1239 9.42456C24.8943 10.195 25.9393 10.6278 27.0288 10.6278C28.1184 10.6278 29.1633 10.195 29.9337 9.42456C30.7041 8.65413 31.137 7.60921 31.137 6.51966C31.137 5.43011 30.7041 4.38518 29.9337 3.61475C29.1633 2.84432 28.1184 2.4115 27.0288 2.4115C25.9393 2.4115 24.8943 2.84432 24.1239 3.61475C23.3535 4.38518 22.9207 5.43011 22.9207 6.51966Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M33.1214 15.3138C32.5624 14.3443 31.7801 13.5223 30.8394 12.9161C29.8988 12.3099 28.827 11.9371 27.7132 11.8286C26.5994 11.7202 25.4758 11.8792 24.4358 12.2925C23.3959 12.7058 22.4696 13.3614 21.7341 14.2048"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M27.0281 23.6093L16.4844 27.9517L27.0281 31.8099L37.5719 27.9517L27.0281 23.6093Z"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M16.4844 27.9508V33.8084"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M21.1703 29.6549V34.5285C21.1711 34.7628 21.2412 34.9917 21.3718 35.1863C21.5025 35.3809 21.6878 35.5325 21.9044 35.6219L26.5906 37.4963C26.8718 37.6061 27.1841 37.6061 27.4653 37.4963L32.1514 35.6219C32.368 35.5325 32.5534 35.3809 32.684 35.1863C32.8147 34.9917 32.8848 34.7628 32.8856 34.5285V29.6549"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
       </svg>
     </i>
```

### web/src/communityLink/icons/SustainabilityIcon.tsx
```diff
@@ -10,23 +10,23 @@ export const SustainabilityIcon = () => {
         <path
           d="M15.8295 21.9537C15.8295 21.9537 17.7352 25.8588 20.9374 25.562C27.4355 24.9684 26.9981 16.3303 29.3724 13.2844C27.362 12.2846 25.1435 11.7747 22.8984 11.7964C20.6532 11.8182 18.445 12.3708 16.4544 13.4093C13.096 15.315 12.8617 18.5172 15.8295 21.9537Z"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M20.4211 18.0018C20.4211 18.0018 16.2036 18.5173 13.2045 25.812"
           stroke={primary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
         <path
           d="M21.1705 2.42604C18.2522 2.42281 15.386 3.19978 12.8689 4.67648C10.3518 6.15318 8.27516 8.27593 6.85411 10.8249C5.43307 13.3739 4.71925 16.2564 4.78659 19.1739C4.85393 22.0914 5.69997 24.9379 7.2371 27.4186L2.42603 37.5719L12.5324 32.7608C14.689 34.1 17.1271 34.9204 19.6546 35.1573C22.1822 35.3941 24.7302 35.041 27.0981 34.1258C29.466 33.2105 31.5891 31.7581 33.3003 29.8829C35.0115 28.0077 36.264 25.7608 36.9593 23.3193C37.6545 20.8777 37.7735 18.3081 37.3069 15.8127C36.8403 13.3174 35.8008 10.9644 34.2702 8.93901C32.7397 6.91365 30.7599 5.27123 28.4867 4.14105C26.2136 3.01087 23.7091 2.42379 21.1705 2.42604Z"
           stroke={secondary}
-          stroke-width="2.5"
-          stroke-linecap="round"
-          stroke-linejoin="round"
+          strokeWidth="2.5"
+          strokeLinecap="round"
+          strokeLinejoin="round"
         />
       </svg>
     </i>
```

### web/src/communityLink/screens/CommunityLinkIndex/CommunityLinkIndex.test.tsx
```diff
@@ -0,0 +1,82 @@
+import React from 'react';
+import {screen} from '@testing-library/react';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {isNative} from 'lib/browsers';
+import {renderWithProviders} from 'support';
+import {CommunityLinkIndex} from './index';
+
+jest.mock('communityLink/hooks/useCurrentBranchQuery');
+jest.mock('lib/browsers');
+
+describe('CommunityLinkIndex', () => {
+  const communityBranch = {
+    name: 'Community Bank Beaconsfield District',
+    number: 123,
+    type: 'community' as const,
+  };
+
+  const corporateBranch = {
+    name: 'Bendigo Corporate Branch',
+    number: 456,
+    type: 'corporate' as const,
+  };
+
+  beforeEach(() => {
+    jest.clearAllMocks();
+    jest.mocked(isNative).mockReturnValue(false);
+  });
+
+  it('renders community branch messaging and link', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: communityBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('OVER $416M CONTRIBUTED')).toBeVisible();
+    expect(screen.getAllByText(communityBranch.name)).toHaveLength(2);
+    expect(screen.getByRole('link', {name: 'Learn about Community Banking'})).toHaveAttribute(
+      'href',
+      'https://www.bendigobank.com.au/community/community-bank/'
+    );
+    expect(screen.queryByRole('button', {name: 'Find and link a local branch'})).not.toBeInTheDocument();
+  });
+
+  it('renders non-community copy when branch type is corporate', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {branch: corporateBranch}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(
+      screen.getByText(
+        "Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive."
+      )
+    ).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows the find branch CTA when no branch is linked', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: {}} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByRole('button', {name: 'Find and link a local branch'})).toBeVisible();
+    expect(screen.queryByText('OVER $416M CONTRIBUTED')).not.toBeInTheDocument();
+    expect(screen.queryByText('Learn about Community Banking')).not.toBeInTheDocument();
+  });
+
+  it('shows an indeterminate loader while loading', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isLoading: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(document.body).toHaveIndeterminateLoader();
+  });
+
+  it('shows the error message when the request fails', () => {
+    jest.mocked(useCurrentBranchQuery).mockReturnValue({data: undefined, isError: true} as any);
+
+    renderWithProviders(<CommunityLinkIndex />);
+
+    expect(screen.getByText('Something went wrong')).toBeVisible();
+  });
+});
```

### web/src/communityLink/screens/CommunityLinkIndex/index.tsx
```diff
@@ -1,28 +1,33 @@
 import React from 'react';
-import {Box, Heading, Stack, Text} from '@chakra-ui/react';
-import {ImageCarousel} from 'communityLink/components/ImageCarousel/ImageCarousel';
+import {Heading, Stack} from '@chakra-ui/react';
+import {BranchLinkedContent} from 'communityLink/components/BranchLinkedContent';
+import {GenericLandingContent} from 'communityLink/components/GenericLandingContent';
 import {ImpactTiles} from 'communityLink/components/ImpactTiles/ImpactTiles';
+import {useCurrentBranchQuery} from 'communityLink/hooks/useCurrentBranchQuery';
+import {ErrorMessage} from 'components';
 import {useNavigationBar} from 'hooks';
+import IndeterminateLoader from 'components/legacy/IndeterminateLoader/Mobile/IndeterminateLoader';
 
 export const CommunityLinkIndex = () => {
   useNavigationBar({title: 'Community Link'}, []);
 
-  return (
-    <Stack spacing={12}>
-      {/* TODO: figure out if there's a better approach than this negative margin -- will break if the main margin ever changes.*/}
-      <Box marginInline={-2}>
-        <ImageCarousel />
-      </Box>
+  const {data: response, isLoading, isError} = useCurrentBranchQuery();
 
-      <Stack spacing={4} textAlign="center">
-        <Heading variant="heading1" sx={{textWrap: 'balance'}}>
-          Your banking is making a difference
-        </Heading>
-        <Text variant="body1.regular" color="fg.secondary" sx={{textWrap: 'balance'}}>
-          Just by using Bendigo Bank, you're doing good. We’re dedicated to helping Australian communities thrive.
-        </Text>
-      </Stack>
+  const currentBranch = response?.branch;
+
+  if (isLoading) return <IndeterminateLoader centered />;
 
+  if (isError) return <ErrorMessage />;
+
+  return (
+    /**
+     * Temporary solution to meet our new designs:
+     * - The 536px is the max width for our new designs, set it here is just a temporary solution, we will move this to the
+     *   layout level when we have more screens using this max width
+     * - The future screen paddingX is 16px, and the current value is 7x, so we add the additional 8px here.
+     */
+    <Stack spacing={10} maxW="536px" marginX="auto" paddingX={2}>
+      {currentBranch ? <BranchLinkedContent {...currentBranch} /> : <GenericLandingContent />}
       <Stack spacing={4}>
         <Heading variant="subheading1">More about our impact</Heading>
         <ImpactTiles />
```

### web/src/communityLink/utils.ts
```diff
@@ -0,0 +1,4 @@
+/** The screen paddingX for our new designs is 16px, so we use a negative margin to take full screen width */
+const fullScreenWidthStyles = {marginX: -4};
+
+export {fullScreenWidthStyles};
```

### web/src/lib/theme/components/text.ts
```diff
@@ -44,7 +44,7 @@ export const Text: ComponentSingleStyleConfig = {
     overline: {
       fontSize: 'xs',
       fontWeight: 'semibold',
-      letterSpacing: '0.06666667em', // 0.7px equivalent
+      letterSpacing: '0.0666666667em', // 0.8px equivalent
       textTransform: 'uppercase',
     },
   },
```


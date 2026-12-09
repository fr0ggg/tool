-- RISUCCHIO D'ANIMA (stella J, beam): il raggio che ruba vita resta. Al primo colpo e poi ogni terzo,
-- l'OMBRA del nemico per terra si illumina di azzurro ai bordi ("SCRIII...") e poi si stacca dal prato
-- come un adesivo: "SCRIIIP!", lui resta senza ombra e rallentato. L'ombra svolazza fino a te come un
-- foglio nel vento e la assorbi (ti cura). Poi ti viene il singhiozzo: "HIC!", ti scappa un fantasmino
-- buffo che vola dritto sul nemico (cerchio azzurro) e gli fa "BU!", lasciandolo confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 240, 255)
	local SHADE = Color3.fromRGB(25, 25, 40)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local EYE = Color3.fromRGB(20, 20, 30)

	local function peel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.shadeBusy = G.now() + 2.6
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local glowRing = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 5.2, 5.2), color = c, neon = true, transp = 0.4, life = 1.6, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
		local shade = S.part({ size = Vector3.new(4.2, 0.12, 4.2), color = item.colors[2] or SHADE, transp = 0.15, life = 2.4 })
		-- cardine sul bordo lontano: l'ombra si solleva da li' come un adesivo
		local hinge = S.face(P + d * 2.1 + UP * 0.1, -d)
		local st = { lift = 0 }
		local function putShade()
			if shade.Parent then
				shade.CFrame = hinge * CFrame.Angles(st.lift, 0, 0) * CFrame.new(0, 0, -2.1)
			end
		end
		putShade()
		S.warn(P, 3, 0.6, c)
		S.say(P + UP * 5, "SCRIII...", c, 0.6)
		S.seq({
			-- SCRIIIP! si stacca
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.lift = 1.4 * S.ease.out(a)
					putShade()
				end)
				S.show("label", P + UP * 6, { tx = "SCRIIIP!", c = c, size = 1.1 })
				S.hit(u, P, 3, 6 * k, { knock = 6, slow = 2.5, fx = item.fx, bag = w })
				S.fade(glowRing, 0.4)
			end },
			-- svolazza fino a te e la assorbi
			{ 0.9, function()
				if not (u.alive and u.root and shade.Parent) then
					return
				end
				local from = shade.Position
				S.anim(0.6, function(a)
					if not (shade.Parent and u.root) then
						return
					end
					local to = u.root.Position + UP * 1.5
					local p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3
					local s = 4.2 * (1 - 0.8 * a)
					shade.Size = Vector3.new(s, 0.12, s)
					shade.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 14) * 0.7, a * 8, math.cos(a * 11) * 0.5)
				end, function()
					S.remove(shade)
					if u.alive then
						G.heal(u, 5 * k, u)
						S.show("sparkle", u.model, { c = c, n = 6 })
					end
				end)
			end },
			-- HIC! il fantasmino del singhiozzo
			{ 1.6, function()
				if not (u.alive and u.root) then
					return
				end
				local en = S.enemy(u, 45)
				local Q = S.ground(en and G.pos(en) or P)
				S.show("label", u.root.Position + UP * 4, { tx = "HIC!", c = WHITE, size = 0.9 })
				S.warn(Q, 2.8, 0.6, c)
				local ghost = {
					S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = WHITE, neon = true, transp = 0.2, life = 1.4 }),
					S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = 1.4 }),
					S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = 1.4 }),
				}
				local from = u.root.Position + UP * 2.5
				local to = Q + UP * 2.5
				local dd = G.flatDir(from, to)
				if dd.Magnitude < 0.1 then
					dd = d
				end
				S.anim(0.6, function(a)
					local p = from:Lerp(to, a) + UP * math.sin(a * math.pi * 3) * 0.6
					local cf = S.face(p, dd)
					ghost[1].CFrame = cf
					ghost[2].CFrame = cf * CFrame.new(-0.3, 0.2, -0.6)
					ghost[3].CFrame = cf * CFrame.new(0.3, 0.2, -0.6)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 5, { tx = "BU!", c = WHITE, size = 1.2 })
					local _, list = S.hit(u, Q, 2.8, 4 * k, { knock = 14, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1, 1, u)
					end
					S.fx("poof", { c = WHITE, pos = to, r = 2 })
					for i = 1, 3 do
						S.fade(ghost[i], 0.25)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.shadeBusy or 0) then
				return
			end
			peel(ps, item, w)
		end,
	}
end

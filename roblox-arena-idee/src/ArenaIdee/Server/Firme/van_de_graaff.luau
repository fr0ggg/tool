-- VAN DE GRAAFF (stella O, aura): l'aura che da' la scossa a chi ti sfiora resta. In piu' accanto a te spunta
-- il generatore: una grande sfera d'argento su una colonna con la cinghia che gira, "VVVMMM...". Ci appoggi
-- la mano e ti si drizzano i capelli: "CAPELLI DRITTI!". Sulla sfera c'e' una pila di piatti di alluminio
-- che si caricano e volano via uno dopo l'altro come frisbee verso il nemico (il cerchio e' l'avviso),
-- "TIN! TIN! TIN!". Quando la pila e' finita, la sfera scarica tutto in una scintilla gigante: "ZAAAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local DARK = Color3.fromRGB(60, 60, 70)
	local BELT = Color3.fromRGB(230, 80, 60)
	local HAIR = Color3.fromRGB(120, 80, 50)
	local NPL = 5
	local NH = 5

	local function generator(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "ZZZ... NESSUNO DA SCUOTERE", SILVER, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u)) + side * 3.5
		local top = B + UP * 7.5
		local L = 3
		local foot = S.part({ size = Vector3.new(2.6, 0.8, 2.6), color = DARK, cf = CFrame.new(B + UP * 0.4), life = L })
		local column = S.part({ shape = "Cylinder", size = Vector3.new(5.5, 1.3, 1.3), color = Color3.fromRGB(240, 240, 235), transp = 0.3, cf = CFrame.new(B + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local belt = S.part({ size = Vector3.new(0.5, 5.4, 0.3), color = BELT, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6), color = cS, mat = "Metal", cf = CFrame.new(top), life = L })
		local plates = {}
		for i = 1, NPL do
			plates[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.8, 1.8), color = cS, mat = "Foil", life = L }), fly = false }
		end
		local hairs = {}
		for i = 1, NH do
			hairs[i] = S.part({ size = Vector3.new(0.2, 1.1, 0.2), color = HAIR, life = 2.4 })
		end
		local st = { hair = 0 }
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			belt.CFrame = CFrame.new(B + UP * 3.5) * CFrame.Angles(0, t * 4, 0) * CFrame.new(0.55, 0, 0)
			local h = 0
			for i = 1, NPL do
				local pl = plates[i]
				if not pl.fly then
					h = h + 1
					local jig = math.sin(t * 40 + i) * 0.06 * st.hair
					pl.p.CFrame = CFrame.new(top + UP * (2.35 + h * 0.22 + jig)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			if hairs[1].Parent and u.alive then
				local head = G.pos(u) + UP * 2.4
				for i = 1, NH do
					local a = (i - (NH + 1) / 2) * 0.45 * st.hair
					local tip = CFrame.new(head) * CFrame.fromAxisAngle(side, a) * CFrame.Angles(math.sin(t * 30 + i) * 0.08, 0, 0)
					hairs[i].CFrame = tip * CFrame.new(0, 0.55 * st.hair, 0)
					hairs[i].Size = Vector3.new(0.2, 0.2 + 0.9 * st.hair, 0.2)
				end
			end
			return u.alive
		end, L)
		S.say(dome, "VVVMMM...", c, 0.8)
		S.anim(0.5, function(a)
			st.hair = S.ease.back(a)
		end)
		S.show("sparkle", top, { c = c, n = 8 })
		G.after(0.35, function()
			if u.alive then
				S.show("label", G.pos(u) + UP * 5, { tx = "CAPELLI DRITTI!", c = c, size = 0.8 })
			end
		end, "vdg capelli")
		local P = S.ground(G.pos(e))
		S.warn(P, 3, 2.3, c)
		-- i piatti volano uno alla volta, dall'alto della pila
		for n = 1, NPL do
			G.after(0.55 + (n - 1) * 0.25, function()
				local pl = plates[NPL - n + 1]
				if not (u.alive and pl.p.Parent) then
					return
				end
				pl.fly = true
				local from = pl.p.Position
				local to = P + UP * (2 + n * 0.25) + side * ((n % 2 == 0) and 0.6 or -0.6)
				S.anim(0.4, function(a)
					if pl.p.Parent then
						local p = from:Lerp(to, a) + UP * (2 * 4 * a * (1 - a))
						pl.p.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 18, math.pi / 2)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", to + UP * 2, { tx = "TIN!", c = cS, size = 0.6 })
					S.hit(u, P, 3, 2 * k, { knock = 3, fx = item.fx, bag = bag })
					S.fade(pl.p, 0.25)
				end)
			end, "vdg piatto")
		end
		G.after(1.75, function()
			if u.alive then
				S.warn(P, 3.6, 0.6, c)
				S.say(dome, "CARICA PIENA!", c, 0.5)
			end
		end, "vdg carica")
		G.after(2.35, function()
			if not u.alive then
				return
			end
			S.fx("bolt", { big = true, c = c, from = top, to = P + UP * 3 })
			S.show("label", P + UP * 7, { tx = "ZAAAP!", c = c, size = 1.4 })
			S.flash(P, c, 6)
			S.hit(u, P, 3.6, 7 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = bag })
		end, "vdg scintilla")
		G.after(2.6, function()
			S.fade(dome, 0.35)
			S.fade(column, 0.35)
			S.fade(belt, 0.35)
			S.fade(foot, 0.35)
		end, "vdg via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				generator(ps, item)
			end, "van_de_graaff")
		end,
	}
end

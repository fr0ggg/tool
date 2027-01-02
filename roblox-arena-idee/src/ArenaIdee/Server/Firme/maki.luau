-- MAKI (stella T, throw): gli otto rotolini lanciati uno dopo l'altro restano. In piu' sotto il nemico si
-- stende una STUOIA DI BAMBU' gigante con sopra il riso e l'alga: "STENDI IL RISO!" (il cerchio avvisa).
-- Le stecche si alzano una dopo l'altra e lo arrotolano dentro un maki enorme: "ARROTOLATO!", e lui resta
-- fermo come il ripieno. Il rotolo dondola avanti e indietro, "DONDOLA...", finche' "SROTOLATO!": la stuoia
-- si spalanca di colpo, le stecche schizzano via a raggiera e il nemico vola fuori tra i chicchi di riso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAMBOO = Color3.fromRGB(200, 185, 120)
	local NORI = Color3.fromRGB(30, 50, 35)
	local RICE = Color3.fromRGB(250, 250, 245)
	local SALMON = Color3.fromRGB(250, 140, 100)
	local NS = 7
	local RR = 2.4

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NORI
		local cR = item.colors[2] or RICE
		local cF = item.colors[3] or SALMON
		local c = G.fxColor(item.fx, cF)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local C = P + UP * RR
		local slats = {}
		for i = 1, NS do
			slats[i] = { p = S.part({ size = Vector3.new(6, 0.25, 0.9), color = BAMBOO, mat = "Wood", life = L }), a = 0, out = 0 }
		end
		local sheet = S.part({ size = Vector3.new(5.6, 0.3, NS * 0.95), color = cR, life = L, cf = CFrame.fromMatrix(P + UP * 0.35, side, UP) })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(5.6, RR * 2 - 0.3, RR * 2 - 0.3), color = cN, life = L, transp = 1 })
		local ends, fills = {}, {}
		for i = 1, 2 do
			ends[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, RR * 2 - 0.6, RR * 2 - 0.6), color = cR, life = L, transp = 1 })
			fills[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.4, 1.4), color = cF, life = L, transp = 1 })
		end
		-- rock = dondolio del rotolo, s = comparsa della stuoia
		local st = { rock = 0, s = 0 }
		S.loop(function(dt, t)
			if not roll.Parent then
				return false
			end
			local Cr = C + d * st.rock * 0.8
			for i = 1, NS do
				local q = slats[i]
				local flat = P + d * ((i - (NS + 1) / 2) * 0.95 * st.s) + UP * 0.15
				local th = (i - 1) / NS * math.pi * 2 + st.rock
				local nrm = (UP * math.cos(th) - d * math.sin(th))
				local rolled = Cr - nrm * RR + nrm * q.out
				local a = q.a
				local pos = flat:Lerp(rolled, a)
				local n = UP:Lerp(nrm, a)
				if n.Magnitude < 0.05 then
					n = d
				end
				q.p.CFrame = CFrame.fromMatrix(pos, side, n.Unit)
			end
			local rcf = CFrame.fromMatrix(Cr, side, UP) * CFrame.Angles(st.rock, 0, 0)
			roll.CFrame = rcf
			ends[1].CFrame = rcf * CFrame.new(2.85, 0, 0)
			ends[2].CFrame = rcf * CFrame.new(-2.85, 0, 0)
			fills[1].CFrame = rcf * CFrame.new(2.9, 0, 0)
			fills[2].CFrame = rcf * CFrame.new(-2.9, 0, 0)
			return S.alive(rec)
		end, L)
		S.anim(0.25, function(a)
			st.s = S.ease.back(a)
		end)
		S.say(P + UP * 6, "STENDI IL RISO!", cR, 0.7)
		S.warn(P, 3.4, 0.95, c)
		S.seq({
			{ 0.6, function()
				for i = 1, NS do
					local q = slats[i]
					G.after((i - 1) * 0.04, function()
						S.anim(0.25, function(a)
							q.a = S.ease.out(a)
						end)
					end, "maki stecca")
				end
			end },
			{ 0.95, function()
				sheet.Transparency = 1
				roll.Transparency = 0
				for i = 1, 2 do
					ends[i].Transparency = 0
					fills[i].Transparency = 0
				end
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ARROTOLATO!", c = cF, size = 1.1 })
				S.hit(u, P, 3.4, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
			end },
			{ 1.3, function()
				S.say(P + UP * 6, "DONDOLA...", cN, 0.6)
				S.warn(P, 4.5, 0.75, c)
				S.anim(0.75, function(a)
					st.rock = math.sin(a * math.pi * 3) * 0.5 * (0.4 + a)
				end)
			end },
			{ 2.05, function()
				st.rock = 0
				for i = 1, NS do
					local q = slats[i]
					S.anim(0.35, function(a)
						q.out = 6 * S.ease.out(a)
					end)
					S.fade(q.p, 0.4)
				end
				roll.Transparency = 1
				for i = 1, 2 do
					ends[i].Transparency = 1
					fills[i].Transparency = 1
				end
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SROTOLATO!", c = cF, size = 1.3 })
				S.show("props", P + UP * 2, { c = cR, c2 = cF, n = 12, mode = "ball" })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 12, fx = item.fx, bag = rec })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "maki")
		end,
	}
end

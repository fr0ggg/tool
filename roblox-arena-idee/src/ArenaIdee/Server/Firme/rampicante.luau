-- RAMPICANTE (stella J, trap): i viticci che afferrano le caviglie restano. In piu' dai tuoi piedi parte
-- un viticcio che serpeggia sul prato fino al nemico (il cerchio verde e' l'avviso) e poi gli si
-- arrampica addosso a spirale come su un palo: "TI ARRAMPICO!", e lo tiene incollato. In cima al
-- viticcio spunta una zucchina... che cresce, cresce, CRESCE fino a diventare una zucca enorme: il
-- viticcio non regge, "CRAC!", e la zucca gli cade in testa: "TONFO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VINE = Color3.fromRGB(50, 120, 45)
	local LEAF = Color3.fromRGB(90, 170, 60)
	local PUMPKIN = Color3.fromRGB(240, 130, 30)
	local NV, NS = 9, 10

	local function seg(p, a, b, th)
		if p.Parent then
			p.Size = Vector3.new(th, th, math.max(0.1, (b - a).Magnitude))
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = item.colors[1] or VINE
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, cL)
			local st = { parts = {} }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					local A = S.ground(G.pos(u) + G.flatDir(G.pos(u), P) * 2)
					local dd = G.flatDir(A, P)
					if dd.Magnitude < 0.1 then
						dd = dir
					end
					local side = Vector3.new(-dd.Z, 0, dd.X)
					S.warn(P, 3, 0.75, c)
					local pts = {}
					for i = 0, NV do
						local f = i / NV
						pts[i] = A:Lerp(P, f) + side * math.sin(f * math.pi * 3) * 1.6 * (1 - f) + UP * 0.25
					end
					for i = 1, NV do
						st.parts[#st.parts + 1] = S.part({ size = Vector3.new(0.4, 0.4, 0.1), color = cV, mat = "Grass", life = 3.6 })
					end
					S.anim(0.6, function(a)
						local reach = a * NV
						for i = 1, NV do
							local f = math.clamp(reach - (i - 1), 0, 1)
							local wig = side * math.sin(G.now() * 12 + i) * 0.15
							seg(st.parts[i], pts[i - 1] + wig, pts[i - 1]:Lerp(pts[i], math.max(0.01, f)) + wig, 0.4)
						end
					end)
				end },
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					local P = st.P
					S.say(P + UP * 7, "TI ARRAMPICO!", cL, 0.9)
					local sp = {}
					for j = 0, NS do
						local ang = j * 0.95
						sp[j] = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.8 + UP * (0.3 + j * 0.5)
					end
					st.top = sp[NS]
					local coil = {}
					for j = 1, NS do
						coil[j] = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = cV, mat = "Grass", life = 3 })
					end
					S.anim(0.3, function(a)
						local reach = a * NS
						for j = 1, NS do
							local f = math.clamp(reach - (j - 1), 0, 1)
							seg(coil[j], sp[j - 1], sp[j - 1]:Lerp(sp[j], math.max(0.01, f)), 0.35)
						end
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 3, 4 * k, { knock = 1, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.8)
						end
						S.show("label", P + UP * 4, { tx = "STRETTO!", c = cV, size = 0.8 })
					end)
					st.coil = coil
				end },
				{ 1.35, function()
					if not (S.alive(rec) and u.alive and st.top) then
						return
					end
					local P, top = st.P, st.top
					S.part({ size = Vector3.new(1.4, 0.1, 1), color = cL, life = 1.4, cf = CFrame.new(top + UP * 0.3) * CFrame.Angles(0.4, 1, 0) })
					local ok, pk = pcall(S.prop, "food_round", "pumpkin", { item.colors[3] or PUMPKIN, cV }, 1)
					if not (ok and pk) then
						return
					end
					st.pk = pk
					S.remove(pk, 2.2)
					S.place(pk, CFrame.new(top + UP * 1.2))
					S.grow(pk, 0.3, 2.4, 0.9)
					for i = 1, 3 do
						G.after((i - 1) * 0.3, function()
							S.show("label", top + UP * (3 + i), { tx = (i < 3) and "cresce..." or "CRESCE!", c = PUMPKIN, size = 0.5 + i * 0.2 })
						end, "rampicante cresce")
					end
					S.warn(P, 3.6, 0.95, c)
				end },
				{ 2.3, function()
					if not (S.alive(rec) and u.alive and st.pk and st.pk.Parent) then
						return
					end
					local P = st.P
					S.say(st.top, "CRAC!", cV, 0.6)
					local from = S.cf(st.pk).Position
					S.anim(0.2, function(a)
						if st.pk.Parent then
							S.place(st.pk, CFrame.new(from:Lerp(P + UP * 1.5, a * a)))
						end
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TONFO!", c = PUMPKIN, size = 1.4 })
						S.fx("thud", { pos = P, r = 3.6 })
						S.hit(u, P, 3.6, 9 * k, { knock = 14, up = 12, fx = item.fx, bag = rec })
						S.fade(st.pk, 0.6)
						for j = 1, #(st.coil or {}) do
							S.fade(st.coil[j], 0.5)
						end
						for i = 1, #st.parts do
							S.fade(st.parts[i], 0.5)
						end
					end)
				end },
			})
		end,
	}
end

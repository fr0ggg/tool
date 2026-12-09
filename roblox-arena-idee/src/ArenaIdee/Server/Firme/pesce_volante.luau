-- PESCE VOLANTE (stella P, summon): i tre pesci che saltano addosso restano. Ogni tanto il primo grida
-- "SQUADRIGLIA, DECOLLO!": ai suoi piedi si apre una pozza azzurra e ne schizzano fuori tre pesci volanti
-- con le pinne aperte come ali. Salgono in formazione a V sopra il nemico lasciando scie colorate, poi
-- uno dopo l'altro fanno la picchiata acrobatica (il cerchio avvisa): "PLUF! PLUF! SPLASH!".
-- L'ultimo arriva di pancia e lo sbalza in alto; poi tutti fanno "FLAP FLAP" e spariscono in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 200, 250)
	local SILVER = Color3.fromRGB(210, 220, 230)
	local POOL = Color3.fromRGB(60, 160, 230)

	local function airshow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = { item.colors[1] or SKY, item.colors[2] or SILVER, item.colors[3] or POOL }
		local c = G.fxColor(item.fx, cols[1])
		S.hold(me, 2.6)
		S.say(model, "SQUADRIGLIA, DECOLLO!", cols[1], 0.8)
		local L = 2.8
		local base = S.ground(me.pos)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = POOL, transp = 0.2, neon = true, life = L, cf = CFrame.new(base + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		S.show("ring", base + UP * 0.3, { c = POOL, r = 3, dur = 0.5 })
		local mid = (base + S.ground(G.pos(t))) / 2
		local fish = {}
		for i = 1, 3 do
			local ok, f = pcall(S.prop, "fish", "flying_fish", { cols[1], cols[2], cols[3] }, 2)
			if not ok or not f then
				f = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 2), color = cols[1] })
			end
			S.remove(f, L)
			fish[i] = f
			local slot = mid + UP * 11 + Vector3.new((i - 2) * 3, 0, 0) + Vector3.new(0, (i == 2) and 1.5 or 0, 0)
			S.fly(f, base + UP, slot, 0.5, 4)
		end
		local P
		local hits = { { 3, 3, 3, "PLUF!" }, { 3, 3, 3, "PLUF!" }, { 4, 5, 4.5, "SPLASH!" } }
		S.seq({
			{ 0.5, function()
				if not t.alive then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 4.5, 1.15, c)
			end },
		})
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.25, function()
				local f = fish[i]
				if not (P and f.Parent and S.alive(rec)) then
					return
				end
				local from = S.cf(f).Position
				local goal = P + UP * 1.5
				local trail = {}
				S.anim(0.4, function(a)
					if not f.Parent then
						return
					end
					local e = a * a
					local p = from:Lerp(goal, e) + UP * math.sin(a * math.pi) * 3
					local nxt = from:Lerp(goal, math.min(1, e + 0.05)) + UP * math.sin(math.min(1, a + 0.05) * math.pi) * 3
					if (nxt - p).Magnitude > 0.01 then
						S.place(f, CFrame.lookAt(p, nxt) * CFrame.Angles(0, 0, a * 6))
					end
					if #trail < 4 and a > #trail * 0.22 then
						trail[#trail + 1] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cols[i], neon = true, pos = p, life = 0.8 })
						S.fade(trail[#trail], 0.6)
					end
				end, function()
					if not (S.alive(rec) and me.model) then
						return
					end
					local h = hits[i]
					S.show("label", P + UP * (4 + i), { tx = h[4], c = cols[i], size = 0.8 + i * 0.15 })
					S.fx("pop", { c = POOL, pos = P + UP, r = h[3] })
					S.hit(me, P, h[3], h[1] * k, { knock = 6 + i * 4, up = (i == 3) and 30 or 0, fx = item.fx, bag = rec })
					S.place(f, CFrame.new(P + UP * 0.6 + Vector3.new((i - 2) * 1.6, 0, 0)) * CFrame.Angles(0, 0, math.pi / 2))
				end)
			end, "pesce_volante")
		end
		S.seq({
			{ 1.9, function()
				if P then
					S.say(P + UP * 4, "FLAP FLAP!", cols[2], 0.6)
				end
			end },
			{ 2.4, function()
				for i = 1, 3 do
					if fish[i].Parent then
						S.fx("poof", { c = cols[2], pos = S.cf(fish[i]).Position, r = 1.5 })
						S.remove(fish[i])
					end
				end
				S.fade(pool, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return airshow(me, t, rec)
				end,
			}
		end,
	}
end

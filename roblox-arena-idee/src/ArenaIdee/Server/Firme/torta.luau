-- TORTA (stella B): lanci una torta alla panna in faccia al nemico: "SPLAT!", tutto bianco, non sa piu'
-- dove andare (confuso). Poi sotto i suoi piedi si sforna una CROSTATA GIGANTE: la pasta frolla si
-- allarga (il cerchio avvisa), la marmellata la riempie e lo incolla, "SPLOF!", e dall'alto arrivano le
-- strisce di pasta una alla volta a fare la grata, "TAC! TAC! TAC! TAC!". Alla fine una nuvola di
-- zucchero a velo: "CROSTATA PRONTA!", e lui vola via tutto infarinato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local PINK = Color3.fromRGB(255, 160, 200)
	local CRUST = Color3.fromRGB(225, 165, 85)
	local JAM = Color3.fromRGB(200, 40, 60)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local R = 5

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local cJ = item.colors[3] or JAM
		rec.bits = {}
		local function keep(p)
			rec.bits[#rec.bits + 1] = p
			return p
		end
		local pie = S.model(item, { height = 1.2 * sz })
		rec.model = pie
		S.place(pie, CFrame.new(G.pos(u) + dir * 2 + UP * 2))
		S.grow(pie, 0.3, 1, 0.3)
		S.say(u.model, "TORTA IN ARRIVO!", PINK, 1)
		local victim, impact

		-- 1) la torta in faccia (si vede arrivare per 0,6 s)
		S.seq({ { 0.4, function()
			if not (S.alive(rec) and u.alive and pie.Parent) then
				return
			end
			local e = S.enemy(u, 40)
			impact = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
			S.warn(impact, 2.8, 0.6, CREAM)
			local from = S.cf(pie).Position
			S.anim(0.6, function(a)
				if not pie.Parent then
					return
				end
				local p = from:Lerp(impact + UP * 2.5, a) + UP * (12 * a * (1 - a))
				S.place(pie, CFrame.lookAt(p, p + dir) * CFrame.Angles(a * 6, 0, 0))
			end, function()
				if not S.alive(rec) then
					return
				end
				S.remove(pie)
				S.fx("poof", { pos = impact + UP * 2.5, r = 3, c = CREAM })
				S.show("label", impact + UP * 5, { tx = "SPLAT!", c = PINK })
				local _, list = S.hit(u, impact + UP, 2.8, 7 * k, { fx = item.fx, knock = 8, bag = rec })
				victim = list[1] and list[1].u
				for i = 1, #list do
					local t = list[i].u
					S.status(t, "confuse", 2.5, 1, u)
					S.show("tint", t, { c = CREAM, dur = 2.5 })
					if t.model then
						S.say(t.model, "TUTTO BIANCO!", CREAM, 1.2)
					end
				end
			end)
		end } })

		-- 2) la crostata gigante sotto i suoi piedi
		local P, d, side
		local strips = {}
		S.seq({
			{ 1.5, function()
				if not (S.alive(rec) and u.alive and impact) then
					return
				end
				P = victim and victim.alive and S.ground(G.pos(victim)) or impact
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				side = Vector3.new(-d.Z, 0, d.X)
				S.say(P + UP * 6, "E ORA... CROSTATA!", PINK, 1)
				S.warn(P, R, 0.7, CRUST)
				local base = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1, 1), color = CRUST, mat = "Sand", life = 4.5 }))
				S.anim(0.5, function(a)
					if base.Parent then
						local r = 1 + (R * 2 + 0.6) * S.ease.back(a)
						base.Size = Vector3.new(0.8, r, r)
						base.CFrame = CFrame.new(P + UP * 0.4) * FLAT
					end
				end)
			end },
			{ 2.2, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				local jam = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2 - 0.6, R * 2 - 0.6), color = cJ, mat = "Glass", life = 3.8,
					cf = CFrame.new(P + UP * 0.75) * FLAT }))
				S.anim(0.25, function(a)
					if jam.Parent then
						jam.CFrame = CFrame.new(P + UP * (0.6 + 0.35 * a)) * FLAT
					end
				end)
				S.show("label", P + UP * 5, { tx = "SPLOF!", c = cJ, size = 1.1 })
				local _, list = S.hit(u, P, R, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 2, 1, u)
				end
				-- le strisce di pasta compaiono in alto (si vedono 0,6 s prima di cadere)
				S.warn(P, R, 1.6, PINK)
				local offs = { { side, -1.4 }, { side, 1.4 }, { d, -1.4 }, { d, 1.4 } }
				for i = 1, 4 do
					local o = offs[i]
					local along = (o[1] == side) and d or side
					local p = keep(S.part({ size = Vector3.new(1, 0.45, R * 2), color = CRUST, mat = "Sand", life = 3.6,
						cf = CFrame.lookAt(P + o[1] * o[2] + UP * 9, P + o[1] * o[2] + UP * 9 + along) }))
					strips[i] = { p = p, at = P + o[1] * o[2], along = along }
				end
			end },
			{ 2.8, function()
				for i = 1, 4 do
					G.after((i - 1) * 0.3, function()
						local s = strips[i]
						if not (S.alive(rec) and u.alive and s and s.p.Parent) then
							return
						end
						local top = s.at + UP * (1.05 + i * 0.1)
						local from = s.p.Position
						S.anim(0.18, function(a)
							if s.p.Parent then
								s.p.CFrame = CFrame.lookAt(from:Lerp(top, a * a), from:Lerp(top, a * a) + s.along)
							end
						end, function()
							S.show("label", top + UP * 3, { tx = "TAC!", c = CRUST, size = 0.8 })
							S.line(u, top - s.along * R, top + s.along * R, 2.2, 3 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
						end)
					end, "torta grata")
				end
			end },
			{ 4.2, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.show("label", P + UP * 8, { tx = "CROSTATA PRONTA!", c = PINK, size = 1.3 })
				S.fx("cloud", { c = Color3.fromRGB(255, 255, 255), pos = P + UP * 2, r = 6, time = 0.8 })
				S.show("sparkle", P + UP * 3, { c = CREAM, c2 = PINK, n = 10 })
				S.hit(u, P, R, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
				for _, p in ipairs(rec.bits) do
					if p.Parent then
						S.fade(p, 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.2
			rec.expires = G.now() + 5.2
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.remove(rec.model)
			end
		end,
	}
end

-- RINOCERONTE (stella B): arriva sbuffando due getti di vapore dalle narici ("SBUFF!").
-- In battaglia la CARICA SFONDATUTTO: raspa tre volte con la zampa (polvere e sbuffi neri, la barra
-- della PRESSIONE sale), sulla corsia verso il nemico compaiono i cerchi e spuntano casse e barili.
-- Poi parte a testa bassa: sfonda le casse (pezzi che volano, "CRASH!"), e chi prende viene lanciato in
-- aria dal corno. In fondo frena sgommando, alza la testa e soffia vapore: "SNORT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(235, 235, 235)
	local SOOT = Color3.fromRGB(60, 60, 65)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local HORN = Color3.fromRGB(240, 220, 180)

	local function nose(me)
		local h = math.clamp(me.height or 4, 3, 12)
		local r = math.clamp(me.radius or 2, 1, 8)
		return G.pos(me) + me.facing * (r + 0.8) + UP * (h * 0.05)
	end

	local function puff(me, c, n)
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		for i = -1, 1, 2 do
			local p0 = nose(me) + side * (0.35 * i)
			local b = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, transp = 0.2, life = 1 })
			S.anim(0.7, function(a)
				if b.Parent then
					local s = 0.6 + 1.8 * a
					b.Size = Vector3.new(s, s, s)
					b.Transparency = 0.2 + 0.8 * a
					b.CFrame = CFrame.new(p0 + me.facing * (2.5 * a) + side * (i * a) + UP * (0.8 * a))
				end
			end, function()
				S.remove(b)
			end)
		end
	end

	local function charge(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, SOOT)
		S.hold(me, 3.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.show("meter", model, { tx = "PRESSIONE", c = Color3.fromRGB(255, 120, 60), dur = 1.1 })
		-- 1) raspa tre volte
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.33, function()
					if not (me.alive and model.Parent) then
						return
					end
					if t.alive then
						me.facing = G.flatDir(me.pos, G.pos(t))
					end
					S.pose(model, "LegFR", CFrame.Angles(math.rad(-40), 0, 0), 0.1)
					G.after(0.16, function()
						if model.Parent then
							S.pose(model, "LegFR", CFrame.Angles(math.rad(25), 0, 0), 0.1)
						end
					end, "raspa")
					S.fx("thud", { pos = me.pos - me.facing * 1, r = 2 })
					puff(me, c)
					S.say(model, (i == 3) and "SBUFFFF!" or "SBUFF...", STEAM, 0.3)
				end },
			})
		end
		-- 2) corsia: cerchi + casse e barili
		local start, dir, len, crates
		S.seq({
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				start = me.pos
				dir = t.alive and G.flatDir(start, G.pos(t)) or me.facing
				me.facing = dir
				len = math.clamp((G.pos(t) - start).Magnitude + 8, 16, 30) * math.min(1.3, sz)
				for i = 1, 5 do
					S.warn(S.ground(start + dir * (len * i / 5)), 3.2, 0.75, Color3.fromRGB(255, 120, 60))
				end
				crates = {}
				local side = Vector3.new(-dir.Z, 0, dir.X)
				for i = 1, 3 do
					local at = S.ground(start + dir * (len * (0.2 + i * 0.2)) + side * ((i - 2) * 1.6))
					local m
					if i == 2 then
						m = S.prop("barrel", "barrel", { Color3.fromRGB(120, 80, 40), SOOT }, 2.6)
					else
						m = S.prop("box", "crate", { WOOD, Color3.fromRGB(110, 70, 35) }, 2.2)
					end
					S.place(m, S.face(at, dir))
					S.grow(m, 0.2, 1, 0.3)
					S.remove(m, 3)
					crates[i] = { m = m, at = at, smashed = false }
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.3)
			end },
			-- 3) la carica
			{ 1.7, function()
				if not (me.alive and S.alive(rec) and start) then
					return
				end
				S.say(model, "RAAAMB!", Color3.fromRGB(255, 120, 60), 0.7)
				local seen = {}
				local p0 = me.pos
				local last = p0
				local dustAt = 0
				S.anim(0.7, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(p0 + dir * (len * a))
					me.pos = p
					me.facing = dir
					local hits = S.sweep(me, last + UP, p + UP, 2.4 * sz, 10 * k, { knock = 25, up = 75, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "TOSS!", c = HORN })
						S.fx("dash", { model = hits[i].model, c = HORN })
					end
					last = p
					for i = 1, #crates do
						local cr = crates[i]
						if not cr.smashed and (Vector3.new(cr.at.X - p.X, 0, cr.at.Z - p.Z)).Magnitude < 3 then
							cr.smashed = true
							if cr.m.Parent then
								local side = Vector3.new(-dir.Z, 0, dir.X) * ((i % 2 == 0) and 1 or -1)
								S.fly(cr.m, cr.at, S.ground(cr.at + side * 7 + dir * 4) + UP, 0.6, 6, function()
									if cr.m.Parent then
										S.fade(cr.m, 0.4)
									end
								end, 2)
								S.show("props", cr.at + UP, { c = WOOD, mode = "cube", n = 6 })
								S.show("label", cr.at + UP * 4, { tx = "CRASH!", c = WOOD })
							end
						end
					end
					if a >= dustAt then
						dustAt = a + 0.2
						S.fx("thud", { pos = p, r = 2.5 })
					end
				end, function()
					if not me.alive then
						return
					end
					-- 4) frenata e sbuffo
					S.fx("uproot", { pos = me.pos + dir * 2, r = 3 })
					S.pose(model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.15)
					puff(me, STEAM)
					S.say(model, "SNORT!", STEAM, 0.9)
					G.after(0.5, function()
						if model.Parent then
							S.pose(model, "Head", CFrame.new(), 0.3)
						end
					end, "rino testa")
				end)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.hold(me, 1.2)
					S.say(me.model, "SBUFF!", STEAM, 1)
					puff(me, STEAM)
					G.after(0.4, function()
						if me.alive then
							puff(me, STEAM)
							S.shake(me.pos, 0.8)
						end
					end, "rino sbuffo")
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 30,
				pause = 3,
				next = G.now() + 1.4,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					return charge(me, t, rec)
				end,
			}
		end,
	}
end

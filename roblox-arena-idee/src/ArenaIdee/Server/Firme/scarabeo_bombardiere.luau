-- SCARABEO BOMBARDIERE (stella N, beam): lo scarabeo spruzza come sempre. Ogni tanto pero' diventa un
-- piccolo BOLLITORE: si gira di schiena verso il nemico, sulla schiena due ampolline (blu e arancio) si
-- mescolano girando, la lancetta della pressione sale e lui fischia "FIIIII!" (la corsia accesa e' l'avviso).
-- "PFUMM!": parte un grosso sbuffo da cartone animato che rotola sulla corsia e spinge via chi trova, e il
-- rinculo fa schizzare lo scarabeo dalla parte opposta con un saltello: "FIU', CHE CALDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 130, 255)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local PUFF = Color3.fromRGB(255, 245, 230)

	local function kettle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local h = S.height(model)
		local hv = me.hover or 0
		S.hold(me, 2.6)
		S.say(model, "MESCOLO...", BLUE, 0.7)
		local O = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { mix = 0, turn = true }
		local f1 = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = item.colors[2] or BLUE, neon = true, life = 1.6 })
		local f2 = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = item.colors[1] or ORANGE, neon = true, life = 1.6 })
		-- le ampolline girano una attorno all'altra sulla schiena; lui resta di schiena verso il nemico
		S.anim(1.6, function(a)
			if st.turn and me.alive then
				me.facing = -d
			end
			local top = me.pos + UP * (h * 0.9 + 0.4)
			local ang = a * a * 30
			local r = 0.5 * (1 - a * 0.6)
			f1.Position = top + side * math.cos(ang) * r + d * math.sin(ang) * r
			f2.Position = top - side * math.cos(ang) * r - d * math.sin(ang) * r
		end)
		local back = O + d * (h * 0.5) + UP * (h * 0.4)
		S.seq({
			{ 0.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				if t.alive then
					P = S.ground(G.pos(t))
					d = G.flatDir(O, P)
				end
				S.fx("line", { c = c, from = O + UP * 0.2, to = P + d * 3 + UP * 0.2, w = 2.4 })
				S.warn(P, 3, 0.9, c)
				S.show("meter", model, { tx = "PRESSIONE", c = c, dur = 0.85 })
			end },
			{ 0.7, function()
				if me.alive then
					S.show("smoke", back, { c = PUFF, n = 3 })
				end
			end },
			{ 0.9, function()
				if me.alive then
					S.say(model, "FIIIII!", PUFF, 0.5)
				end
			end },
			-- PFUMM! lo sbuffo rotola sulla corsia
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", back + UP * 3, { tx = "PFUMM!", c = c, size = 1.2 })
				local seen = {}
				local puffs = {}
				for i = 1, 4 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = i % 2 == 0 and c or PUFF, transp = 0.15, life = 0.8 })
				end
				local A = back
				local Z = P + d * 2.5 + UP * 1.2
				local last = A
				S.anim(0.4, function(a)
					local p = A:Lerp(Z, S.ease.out(a))
					for i = 1, 4 do
						local q = A:Lerp(p, 1 - (i - 1) * 0.12)
						local s = 1 + a * 2.2 - i * 0.2
						puffs[i].Size = Vector3.new(s, s, s)
						puffs[i].Position = q + UP * math.sin(a * 9 + i) * 0.4
					end
					S.sweep(me, last, p, 2, 7 * k, { knock = 38, up = 6, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					for i = 1, 4 do
						S.fade(puffs[i], 0.3)
					end
					S.fx("poof", { c = PUFF, pos = Z, r = 3 })
					S.hit(me, P, 2.8, 3 * k, { knock = 12, fx = item.fx, bag = rec, skip = seen })
				end)
				-- il rinculo: saltello dalla parte opposta
				st.turn = false
				local R = S.ground(O - d * 5)
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = S.ground(O:Lerp(R, a))
						me.hover = hv + 4 * a * (1 - a) * 3
						me.facing = -d
					end
				end, function()
					me.hover = hv
				end)
			end },
			{ 1.9, function()
				if me.alive and model.Parent then
					S.say(model, "FIU', CHE CALDO!", c, 0.8)
					S.show("smoke", me.pos + UP * h, { c = PUFF, n = 4 })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return kettle(me, t, rec)
				end,
			}
		end,
	}
end

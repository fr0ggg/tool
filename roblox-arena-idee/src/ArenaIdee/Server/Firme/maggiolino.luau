-- MAGGIOLINO (stella N, throw): il maggiolino vola goffo come sempre. Ogni tanto pero' si prepara al
-- DECOLLO come fanno davvero i maggiolini: pompa la pancia "UNO... DUE... TRE..." gonfiandosi, apre le
-- elitre come i portelloni di un aereo cargo e parte rombando "BRRRRR!" basso basso sulla corsia accesa.
-- Non riesce a salire: sbatte addosso al nemico "TONK!", rimbalza per terra un'altra volta (cerchietto
-- d'avviso) "BONK!" e atterra tutto stordito con le stelline: "STO BENE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(240, 225, 190)
	local STAR = Color3.fromRGB(255, 230, 80)

	local function takeoff(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or Color3.fromRGB(150, 95, 50)
		local c = G.fxColor(item.fx, STAR)
		local h = S.height(model)
		local hv = me.hover or 0
		S.hold(me, 3)
		local st = { open = 0, pump = 0 }
		local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * h * 0.5, color = CREAM, life = 2.9 })
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(h * 0.45, 0.15, h * 0.9), color = cS, life = 2.9 })
		end
		-- pancia che pompa ed elitre che si aprono seguono il maggiolino
		S.loop(function()
			if not (belly.Parent and me.alive) then
				return false
			end
			local cf = S.face(me.pos, me.facing) + UP * (me.hover or 0)
			local s = h * (0.45 + 0.25 * st.pump)
			belly.Size = Vector3.new(s, s, s)
			belly.CFrame = cf * CFrame.new(0, h * 0.35, h * 0.25)
			for i = 1, 2 do
				local sg = i == 1 and -1 or 1
				wings[i].CFrame = cf * CFrame.new(sg * h * 0.2, h * 0.75, 0) * CFrame.Angles(0, 0, sg * st.open * 1.1) * CFrame.new(sg * h * 0.22, 0, 0)
			end
			return true
		end, 2.9)
		local words = { "UNO...", "DUE...", "TRE..." }
		for i = 1, 3 do
			G.after((i - 1) * 0.35, function()
				if me.alive and model.Parent then
					S.show("label", me.pos + UP * (h + 2), { tx = words[i], c = CREAM, size = 0.6 + i * 0.1 })
					S.anim(0.3, function(a)
						st.pump = math.sin(a * math.pi) * i / 3
					end)
				end
			end, "maggiolino pompa")
		end
		local O = me.pos
		local P, d
		S.seq({
			{ 0.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				P = S.ground(t.alive and G.pos(t) or (O + me.facing * 10))
				d = G.flatDir(O, P)
				S.fx("line", { c = c, from = O + UP * 0.2, to = P + d * 2 + UP * 0.2, w = 2 })
				S.warn(P, 2.6, 0.8, c)
			end },
			{ 0.9, function()
				if me.alive then
					S.anim(0.2, function(a)
						st.open = a
					end)
					S.say(model, "BRRRRR!", cS, 0.6)
				end
			end },
			-- decollo basso: sbatte sul nemico
			{ 1.25, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				local seen = {}
				local last = O + UP
				S.anim(0.4, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(O:Lerp(P, a))
					me.pos = p
					me.facing = d
					me.hover = hv + 1.2 + math.sin(a * 25) * 0.4
					S.sweep(me, last, p + UP, 2.2, 6 * k, { knock = 30, up = 8, stun = 0.3, fx = item.fx, bag = rec }, seen)
					last = p + UP
				end, function()
					if not me.alive then
						return
					end
					S.show("label", P + UP * 4, { tx = "TONK!", c = cS, size = 1.1 })
					S.shake(P, 0.3)
					-- rimbalzo con il suo cerchietto
					local Q = S.ground(P + d * 4)
					S.warn(Q, 2.4, 0.55, c)
					S.anim(0.6, function(a)
						if me.alive then
							me.pos = S.ground(P:Lerp(Q, a))
							me.hover = hv + 16 * a * (1 - a)
						end
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						me.hover = hv
						S.show("label", Q + UP * 3, { tx = "BONK!", c = cS })
						S.fx("thud", { pos = Q, r = 2 })
						S.hit(me, Q, 2.4, 3 * k, { knock = 14, fx = item.fx, bag = rec })
						S.show("glyphs", model, { tx = "*", c = STAR, n = 5, mode = "orbit" })
						S.anim(0.2, function(a)
							st.open = 1 - a
						end)
					end)
				end)
			end },
			{ 2.5, function()
				if me.alive and model.Parent then
					S.say(model, "STO BENE!", STAR, 0.7)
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
				pause = 2.8,
				fn = function(me, t)
					return takeoff(me, t, rec)
				end,
			}
		end,
	}
end

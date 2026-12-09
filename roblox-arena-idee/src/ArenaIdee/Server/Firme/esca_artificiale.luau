-- ESCA ARTIFICIALE (stella P, summon): i pesciolini finti e luccicanti fanno da esca come sempre. In piu'
-- ogni tanto il primo grida "SONO VERO! GIURO!" e fa la sua danza attorno al nemico: la sua lenza gli gira
-- intorno giro dopo giro, dai piedi fino al petto (il cerchio argento e' l'avviso), "AGGROVIGLIATO!", e lui
-- resta impacciato. Poi "ZING!": la lenza si tende di colpo e lo fa girare come una trottola, sbalzandolo
-- via. Il pesciolino: "ERA FINTO, EH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local RED = Color3.fromRGB(220, 60, 50)
	local LINE = Color3.fromRGB(240, 250, 255)
	local NB = 14

	local function tangle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or SILVER
		local cB = item.colors[2] or RED
		local c = G.fxColor(item.fx, cA)
		local L = 3.2
		S.hold(me, L)
		S.say(model, "SONO VERO! GIURO!", cB, 0.8)
		local P = S.ground(G.pos(t))
		S.warn(P, 3.2, 1.3, c)
		local beads = {}
		for i = 1, NB do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = LINE, neon = true, transp = 1, life = L })
		end
		local thread = S.part({ size = Vector3.new(0.08, 0.08, 1), color = LINE, transp = 0.2, life = L })
		local st = { n = 0, spin = 1.5, out = 0 }
		S.loop(function(dt, tt)
			if not (thread.Parent and model.Parent) then
				return false
			end
			local cp = (t.alive and G.pos(t)) or (P + UP * 3)
			local top = model:GetPivot().Position
			for i = 1, NB do
				local b = beads[i]
				if i <= st.n then
					local an = i * 1.1 + tt * st.spin
					local r = 1.7 + st.out
					b.Transparency = 0
					b.Position = cp + Vector3.new(math.cos(an) * r, -2.4 + i * 0.25 + st.out * 0.5, math.sin(an) * r)
					top = b.Position
				end
			end
			local a = model:GetPivot().Position
			thread.Size = Vector3.new(0.08, 0.08, math.max(0.1, (top - a).Magnitude))
			thread.CFrame = CFrame.lookAt((a + top) / 2, top)
			return true
		end, L)
		-- la danza: un giro di lenza in piu' ogni 0.09 s
		S.anim(1.25, function(a)
			st.n = math.floor(a * NB + 0.5)
		end)
		S.seq({
			{ 1.3, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				S.show("label", G.pos(t) + UP * 4.5, { tx = "AGGROVIGLIATO!", c = cA, size = 0.9 })
				S.hitOne(me, t, 3 * k, { knock = 0, stun = 0.5, slow = 1.6, fx = item.fx, bag = rec })
			end },
			{ 1.75, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 3.6, 0.65, c)
				S.anim(0.6, function(a)
					st.spin = 1.5 + a * 14
				end)
			end },
			{ 2.42, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.4, function(a)
					st.out = a * 5
				end)
				S.show("label", P + UP * 5, { tx = "ZING!", c = LINE, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = cA, n = 8, r = 2 })
				local _, list = S.hit(me, P, 3.6, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, me.owner)
				end
				if model.Parent then
					S.say(model, "ERA FINTO, EH!", cB, 0.7)
				end
			end },
			{ 2.85, function()
				for i = 1, NB do
					S.fade(beads[i], 0.25)
				end
				S.fade(thread, 0.25)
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
				range = 26,
				pause = 2.8,
				fn = function(me, t)
					return tangle(me, t, rec)
				end,
			}
		end,
	}
end

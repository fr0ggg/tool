-- GRANCHIO VIOLINISTA (stella P, summon): la banda di granchietti che pizzica resta. Ogni tanto il capo
-- fischia "FIUUU!" e dalla sabbia attorno al nemico sbucano quattro cugini con la chela gigante: fanno il
-- loro saluto vero, agitano la chela uno dopo l'altro, "EHI! EHI! EHI! EHI!", come un'ola che gli gira
-- intorno (il cerchio e' l'avviso) e gli fa girare la testa. Poi ognuno spinge verso di lui una pallina
-- di sabbia che rotolando diventa enorme: "PALLE DI SABBIA!", e tutte e quattro si scontrano su di lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(250, 130, 40)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local SAND = Color3.fromRGB(225, 200, 140)

	local function wave(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or ORANGE
		local cB = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cA)
		S.say(model, "FIUUU!", cA, 0.6)
		local P = S.ground(G.pos(t))
		local L = 2.7
		local crabs = {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			crabs[i] = {
				out = out,
				body = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.8, 1.2), color = cB, mat = "SmoothPlastic", life = L }),
				claw = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.7, 0.7), color = cA, mat = "SmoothPlastic", life = L }),
				eye1 = S.part({ size = Vector3.new(0.15, 0.6, 0.15), color = cA, life = L }),
				eye2 = S.part({ size = Vector3.new(0.15, 0.6, 0.15), color = cA, life = L }),
				ball = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = SAND, mat = "Sand", transp = 1, life = L }),
			}
			S.fx("poof", { c = SAND, pos = P + out * 5, r = 1.2 })
		end
		local st = { up = 0, waving = true, sink = 1, roll = 0 }
		S.anim(0.25, function(a)
			st.sink = 1 - a
		end)
		S.loop(function(dt, tt)
			if not crabs[1].body.Parent then
				return false
			end
			for i = 1, 4 do
				local cr = crabs[i]
				local pos = P + cr.out * 5 + UP * (0.4 - st.sink * 1.2)
				local face = CFrame.lookAt(pos, pos - cr.out)
				-- l'ola: la chela si alza quando l'onda passa da lui
				local lift = st.waving and math.max(0, math.sin(tt * 9 - i * math.pi / 2)) or 0.2
				cr.body.CFrame = face
				cr.claw.CFrame = face * CFrame.new(0.9, 0.3 + lift * 1.4, -0.4) * CFrame.Angles(0, 0, lift * 0.9)
				cr.eye1.CFrame = face * CFrame.new(-0.3, 0.6, -0.4)
				cr.eye2.CFrame = face * CFrame.new(0.3, 0.6, -0.4)
				if st.roll > 0 then
					local s = 0.4 + 2.2 * st.roll
					cr.ball.Transparency = 0
					cr.ball.Size = Vector3.new(s, s, s)
					cr.ball.CFrame = CFrame.new((P + cr.out * 4.2):Lerp(P + cr.out * (s * 0.4), st.roll) + UP * (s / 2)) * CFrame.Angles(st.roll * 12, 0, 0)
				end
			end
			return true
		end, L)
		S.warn(P, 3, 1.1, c)
		for i = 1, 4 do
			G.after(0.15 + i * 0.17, function()
				if crabs[i].body.Parent then
					S.show("label", P + crabs[i].out * 5 + UP * 3, { tx = "EHI!", c = cA, size = 0.7 })
				end
			end, "granchio_violinista")
		end
		S.seq({
			{ 1.1, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "@", c = cA, mode = "spin", n = 4 })
				local _, list = S.hit(me, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
				end
				st.waving = false
				S.say(P + UP * 6, "PALLE DI SABBIA!", SAND, 0.7)
				S.warn(P, 3.5, 0.65, c)
				S.anim(0.6, function(a)
					st.roll = a * a
				end)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBRAM!", c = SAND, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = SAND, n = 10, size = 0.4 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(me, P, 3.5, 7 * k, { knock = 18, up = 12, fx = item.fx, bag = rec })
				st.roll = 0
				for i = 1, 4 do
					S.remove(crabs[i].ball)
				end
			end },
			{ 2.1, function()
				S.anim(0.4, function(a)
					st.sink = a
				end)
			end },
			{ 2.5, function()
				for i = 1, 4 do
					local cr = crabs[i]
					S.remove(cr.body)
					S.remove(cr.claw)
					S.remove(cr.eye1)
					S.remove(cr.eye2)
				end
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
				every = 8,
				range = 26,
				pause = 1,
				fn = function(me, t)
					return wave(me, t, rec)
				end,
			}
		end,
	}
end

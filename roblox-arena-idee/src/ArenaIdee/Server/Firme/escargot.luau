-- ESCARGOT (stella P, summon): le lumachine al burro lente ma inarrestabili restano. Ogni tanto pero' una di
-- loro si mette il cappello da cuoco e fa l'inchino: "IL PIATTO E' SERVITO!". Lancia una campana d'argento
-- da portata che vola e si posa sopra il nemico (il cerchio avvisa): "TLANG!", resta chiuso li' sotto.
-- Poi la lumachina tira su la campana e ne esce una nuvola verde di burro alle erbe che lo fa girare a vuoto:
-- "CHE PROFUMINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local HERB = Color3.fromRGB(120, 200, 90)

	local function serve(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[2] or HERB
		local c = G.fxColor(item.fx, HERB)
		S.hold(me, 2.9)
		local P = S.ground(G.pos(t))
		local L = 3
		local h = S.height(model)
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = WHITE, life = L })
		local puff = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = WHITE, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = SILVER, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SILVER, mat = "Metal", life = L })
		-- dome: dove sta la campana (segue il lumacone finche' non la lancia), bow = inchino, lift = alzata
		local st = { dome = nil, bow = 0, lift = 0, on = true }
		S.loop(function(dt, tt)
			if not (st.on and hat.Parent) then
				return false
			end
			if model.Parent then
				local cf = S.cf(model) * CFrame.new(0, h * 0.5 + 0.9 - st.bow * 0.6, -st.bow * 0.5) * CFrame.Angles(-st.bow * 0.5, 0, 0)
				hat.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				puff.CFrame = cf * CFrame.new(0, 0.8, 0)
			end
			local at = st.dome or (G.pos(me) + UP * (h + 3))
			local dc = CFrame.new(at + UP * (st.lift * 4)) * CFrame.Angles(0, tt * (st.dome and 0 or 6), 0)
			dome.CFrame = dc
			knob.CFrame = dc * CFrame.new(0, 2.6, 0)
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.bow = math.sin(a * math.pi)
		end)
		S.say(model, "IL PIATTO E' SERVITO!", WHITE, 0.8)
		S.warn(P, 3.2, 0.8, c)
		local from = G.pos(me) + UP * (h + 3)
		S.seq({
			{ 0.2, function()
				S.anim(0.6, function(a)
					st.dome = from:Lerp(P, a) + UP * (7 * 4 * a * (1 - a))
				end)
			end },
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.dome = P
				S.show("label", P + UP * 5, { tx = "TLANG!", c = SILVER, size = 1.1 })
				S.hit(me, P, 3.2, 3 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
				S.warn(P, 4, 0.9, c)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.3, function(a)
					st.lift = S.ease.out(a)
				end)
				S.show("smoke", P + UP * 2, { c = cH, n = 10, r = 3.5 })
				S.show("sparkle", P + UP * 3, { c = cH, n = 8 })
				S.say(P + UP * 6, "CHE PROFUMINO!", cH, 0.8)
				local _, list = S.hit(me, P, 4, 6 * k, { knock = 6, up = 6, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, me)
				end
			end },
			{ 2.4, function()
				S.fade(dome, 0.3)
				S.fade(knob, 0.3)
				S.fade(hat, 0.3)
				S.fade(puff, 0.3)
			end },
			{ 2.8, function()
				st.on = false
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			-- le lumachine non servono tutte insieme: ognuna parte un po' dopo l'altra
			rec.chefN = (rec.chefN or 0) + 1
			u.special = {
				every = 9,
				range = 26,
				pause = 2.8,
				next = G.now() + 0.4 + (rec.chefN - 1) * 1.8,
				fn = function(me, t)
					return serve(me, t, rec)
				end,
			}
		end,
	}
end

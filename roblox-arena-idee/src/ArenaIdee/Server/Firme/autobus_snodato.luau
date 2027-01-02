-- AUTOBUS SNODATO (stella Q, mount): il bus lunghissimo che curva ovunque resta. Ogni tanto accosta,
-- "FERMATA A RICHIESTA!", e il soffietto in mezzo, quello a fisarmonica, si mette a SUONARE: si gonfia e si
-- stringe sbuffando tre accordi verso il nemico, "PAA!", "PEE!", "POOOOH!", con le note che volano via (la
-- striscia a terra e' l'avviso). L'ultimo accordo e' cosi' forte che fa tremare tutto: "CAPOLINEA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(55, 55, 60)
	local CHORDS = { { 0.85, "PAA!", 3, 8, 0 }, { 1.45, "PEE!", 3, 10, 0 }, { 2.15, "POOOOH!", 8, 26, 5 } }

	local function play(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or Color3.fromRGB(240, 140, 40)
		local cG = item.colors[2] or Color3.fromRGB(150, 150, 155)
		local c = G.fxColor(item.fx, cO)
		S.hold(me, 2.8)
		local h = S.height(model)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local range = math.min(30, (P - A).Magnitude + 6)
		local L = 2.8
		local slabs = {}
		for i = 1, 6 do
			slabs[i] = S.part({ size = Vector3.new(1, 1, 0.35), color = (i % 2 == 0) and DARK or cG, mat = "Fabric", life = L })
		end
		local strip = S.part({ size = Vector3.new(3, 0.1, range), color = c, neon = true, transp = 0.65, life = 2.4, cf = CFrame.lookAt(A + d * (range / 2) + UP * 0.1, A + d * range + UP * 0.1) })
		local st = { br = 0 }
		S.loop(function()
			if not slabs[1].Parent then
				return false
			end
			if not model.Parent then
				return false
			end
			local cf = S.cf(model) * CFrame.new(0, h * 0.45, 0)
			local gap = 0.45 + 0.5 * st.br
			local sc = 1 + 0.3 * st.br
			for i = 1, 6 do
				slabs[i].Size = Vector3.new(h * 0.7 * sc, h * 0.6 * sc, 0.35)
				slabs[i].CFrame = cf * CFrame.new(0, 0, (i - 3.5) * gap)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "FERMATA A RICHIESTA!", cO, 0.7)
		S.warn(P, 4, 0.8, c)
		for i = 1, #CHORDS do
			local ch = CHORDS[i]
			-- il soffietto si gonfia (si vede arrivare) e poi si stringe di colpo sull'accordo
			G.after(ch[1] - 0.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.4, function(a)
					st.br = S.ease.out(a) * (i == 3 and 1.5 or 1)
				end)
				if i > 1 then
					S.warn(P, 4 + i * 0.5, 0.5, c)
				end
			end, "soffietto gonfia")
			G.after(ch[1], function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local b0 = st.br
				S.anim(0.15, function(a)
					st.br = b0 * (1 - a)
				end)
				local M = A + UP * h * 0.45
				S.show("ring", M, { c = cO, r = 4 + i })
				S.show("glyphs", M + d * 5, { tx = "~o", c = cO, n = 4 + i * 2, mode = "burst" })
				S.show("label", P + UP * (5 + i), { tx = ch[2], c = cO, size = 0.8 + i * 0.2 })
				S.cone(me, A, d, range, 34, ch[3] * k, { knock = ch[4], up = ch[5], stun = (i == 3) and 0.4 or nil, fx = item.fx, bag = rec })
				if i == 3 then
					S.shake(A, 0.6)
					S.show("label", A + UP * (h + 3), { tx = "CAPOLINEA!", c = cG, size = 1.1 })
				end
			end, "soffietto accordo")
		end
		S.seq({ { 2.45, function()
			for i = 1, 6 do
				S.fade(slabs[i], 0.3)
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end

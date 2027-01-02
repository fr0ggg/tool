-- ERBA GATTA (stella N, summon): i tre gatti impazziti per l'erba gatta balzano addosso come sempre. Ogni
-- tanto pero' dal cielo cade uno SCATOLONE di cartone dritto sul nemico (l'ombra rossa e' l'avviso):
-- "TONF!", resta chiuso dentro con solo la testa fuori. Un gatto lo vede e gli brillano gli occhi:
-- "UNA SCATOLA!!". Ci salta dentro anche lui, "CI STO!", e lo scatolone trema tutto tra soffi e fusa,
-- "FFSST! MIAO! PRRR!", finche' le alette si spalancano e il nemico vola fuori: "QUI CI STO SOLO IO.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(196, 150, 95)
	local TAPE = Color3.fromRGB(225, 200, 150)
	local PINK = Color3.fromRGB(255, 150, 200)

	local function box(me, t, rec)
		if rec.scatola or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or Color3.fromRGB(240, 150, 60)
		local c = G.fxColor(item.fx, cC)
		rec.scatola = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local A = me.pos
		local h0 = me.hover or 0
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local W, H = 5, 4.2
		local L = 3.3
		local st = { y = 16, flap = 1.3, shake = 0 }
		local body = S.part({ size = Vector3.new(W, H, W), color = CARD, mat = "Cardboard", life = L })
		local tape = S.part({ size = Vector3.new(W + 0.05, 0.6, 0.2), color = TAPE, life = L })
		local dirs = { d, -d, side, -side }
		local flaps = {}
		for i = 1, 4 do
			flaps[i] = S.part({ size = Vector3.new(W, 0.2, W / 2), color = CARD, mat = "Cardboard", life = L })
		end
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local j = Vector3.new(math.sin(tt * 47), 0, math.cos(tt * 39)) * 0.35 * st.shake
			local ctr = P + UP * (st.y + H / 2) + j
			local cf = CFrame.lookAt(ctr, ctr + d) * CFrame.Angles(0, 0, math.sin(tt * 31) * 0.08 * st.shake)
			body.CFrame = cf
			tape.CFrame = cf * CFrame.new(0, 0.6, -W / 2 - 0.05)
			for i = 1, 4 do
				local hp = ctr + UP * (H / 2) + dirs[i] * (W / 2)
				flaps[i].CFrame = CFrame.lookAt(hp, hp + dirs[i]) * CFrame.Angles(st.flap, 0, 0) * CFrame.new(0, 0, -W / 4)
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "MIAO?", cC, 0.6)
		S.warn(P, 3.6, 0.75, c)
		-- lo scatolone cade
		G.after(0.5, function()
			S.anim(0.25, function(a)
				st.y = 16 * (1 - a * a)
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TONF!", c = CARD, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(me, P, 3.6, 5 * k, { knock = 0, stun = 1.9, fx = item.fx, bag = rec })
			end)
		end, "gatta scatola")
		G.after(0.9, function()
			if me.alive and me.model and me.model.Parent then
				S.say(me.model, "UNA SCATOLA!!", PINK, 0.7)
				S.show("glyphs", G.pos(me) + UP * 3, { tx = "♥", c = PINK, n = 5, mode = "burst" })
			end
		end, "gatta occhi")
		-- il gatto ci salta dentro
		G.after(1.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(0.4, function(a)
				if me.alive then
					me.pos = S.ground(A:Lerp(P, a))
					me.hover = h0 + H * a + 4 * math.sin(a * math.pi)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(me.model, "CI STO!", cC, 0.6)
				S.warn(P, 3.6, 1.1, c)
				st.shake = 1
				S.show("smoke", P + UP * H, { c = Color3.fromRGB(235, 235, 235), n = 8, r = 3, dur = 1 })
			end)
		end, "gatta salto")
		local cries = { "FFSST!", "MIAO!", "PRRR!" }
		for i = 1, 3 do
			G.after(1.65 + i * 0.28, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * (H + 3 + i * 0.6), { tx = cries[i], c = (i == 3) and PINK or cC, size = 0.8 })
				S.hit(me, P, 3.6, 2 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
			end, "gatta zuffa")
		end
		-- le alette si spalancano
		G.after(2.65, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			st.shake = 0
			S.anim(0.12, function(a)
				st.flap = 1.3 - 2.2 * a
			end)
			S.show("label", P + UP * 7, { tx = "SBAM!", c = c, size = 1.3 })
			S.show("props", P + UP * H, { mode = "cube", c = CARD, c2 = TAPE, n = 8, size = 0.5 })
			S.hit(me, P, 3.8, 6 * k, { knock = 24, up = 40, fx = item.fx, bag = rec })
			me.hover = h0 + 1
			S.say(me.model, "QUI CI STO SOLO IO.", cC, 0.9)
		end, "gatta sbam")
		G.after(3.05, function()
			me.hover = h0
			S.fade(body, 0.3)
			S.fade(tape, 0.3)
			for i = 1, 4 do
				S.fade(flaps[i], 0.3)
			end
			rec.scatola = nil
		end, "gatta fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return box(me, t, rec)
				end,
			}
		end,
	}
end

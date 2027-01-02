-- TAMBURINO A CARICA (stella N, summon): l'orsetto col tamburo fa da esca e tutti vogliono zittirlo, come
-- sempre. Ma ogni tanto la chiavetta sulla schiena gira all'impazzata: "BUM BUM BUMBUMBUM!", rulla cosi'
-- veloce che le BACCHETTE gli scappano di mano e volano girando sopra il nemico (il cerchio e' l'avviso).
-- Li' fanno il rullo sulla sua testa, "TA-TA-TA-TA!", e chiudono con un "TAM!". Poi tornano all'orsetto:
-- "ZITTO IO? MAI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 45)
	local WOOD = Color3.fromRGB(230, 200, 150)
	local SKIN = Color3.fromRGB(250, 245, 230)

	local function roll(me, t, rec)
		if rec.tamBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.tamBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		S.hold(me, 2.6)
		local D = M + d * 1.8 + UP * 1.2
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2, 2), color = cR, life = L, cf = CFrame.new(D) * CFrame.Angles(0, 0, math.pi / 2) })
		S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.05, 2.05), color = SKIN, life = L, cf = CFrame.new(D + UP * 0.62) * CFrame.Angles(0, 0, math.pi / 2) })
		local sticks = {}
		for i = 1, 2 do
			sticks[i] = S.part({ size = Vector3.new(0.2, 0.2, 1.8), color = WOOD, mat = "Wood", life = L })
		end
		-- mode: "drum" = rullano sul tamburo, "fly" = volano, "head" = rullano sul nemico
		local st = { mode = "drum", pos = D + UP * 0.7, speed = 10, beat = 0 }
		S.loop(function(dt, tt)
			if not sticks[1].Parent then
				return false
			end
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local base
				if st.mode == "fly" then
					base = CFrame.new(st.pos) * CFrame.Angles(tt * 14 * sgn, tt * 9, 0) * CFrame.new(sgn * 0.6, 0, 0)
				else
					local bob = math.max(0, math.sin(tt * st.speed + (i - 1) * math.pi)) * 0.8
					base = S.face(st.pos + Vector3.new(-d.Z, 0, d.X) * sgn * 0.5 + UP * (0.5 + bob), d) * CFrame.Angles(-0.6 - bob * 0.5, 0, 0)
				end
				sticks[i].CFrame = base
			end
			return true
		end, L)
		S.say(me.model, "BUM BUM BUMBUMBUM!", cR, 0.9)
		S.anim(0.7, function(a)
			st.speed = 10 + 40 * a
		end)
		S.warn(P, 3.5, 1.4, c)
		G.after(0.7, function()
			if not (S.alive(rec) and t.alive) then
				st.mode = "drum"
				return
			end
			st.mode = "fly"
			S.say(drum, "OPS!", cR, 0.5)
			local from = st.pos
			local top = G.pos(t) + UP * 3.2
			S.anim(0.5, function(a)
				st.pos = from:Lerp(top, a) + UP * math.sin(a * math.pi) * 4
			end, function()
				st.mode = "head"
				st.speed = 30
				S.warn(P, 3.5, 0.7, c)
				for i = 1, 4 do
					G.after(0.2 + (i - 1) * 0.14, function()
						if not (S.alive(rec) and me.alive and t.alive) then
							return
						end
						st.pos = G.pos(t) + UP * 2.6
						S.show("label", st.pos + UP * 2 + Vector3.new((i - 2.5) * 0.8, 0, 0), { tx = "TA!", c = WOOD, size = 0.6 })
						S.hitOne(me, t, 2 * k, { knock = 0, stun = 0.25, fx = item.fx, bag = rec })
					end, "tamburino rullo")
				end
				G.after(0.85, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 5.5, { tx = "TAM!", c = cR, size = 1.2 })
					S.fx("pulse", { c = c, pos = P, r = 3.5 })
					S.hit(me, P, 3.5, 4 * k, { knock = 22, up = 6, fx = item.fx, bag = rec })
					st.mode = "fly"
					local back = st.pos
					S.anim(0.5, function(a)
						st.pos = back:Lerp(D + UP * 0.7, a) + UP * math.sin(a * math.pi) * 3
					end, function()
						st.mode = "drum"
						st.speed = 12
						if me.model and me.model.Parent then
							S.say(me.model, "ZITTO IO? MAI!", cR, 0.9)
						end
					end)
				end, "tamburino tam")
			end)
		end, "tamburino volo")
		G.after(3.2, function()
			rec.tamBusy = nil
		end, "tamburino fine")
		return true
	end

	return {
		onUnit = function(me, rec)
			me.special = {
				every = 6,
				range = 35,
				pause = 0.6,
				next = G.now() + 0.5,
				fn = function(m, t)
					return roll(m, t, rec)
				end,
			}
		end,
	}
end

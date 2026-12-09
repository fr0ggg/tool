-- TAFANO (stella N, summon): i due tafani testardi caricano come sempre. Ogni tanto pero' il primo si mette
-- a ronzare attorno alla testa del nemico, "ZZZ... NON MI PRENDI!", e sopra di lui compare uno
-- SCACCIAMOSCHE gigante che prova a schiacciarlo. Il tafano schiva ogni volta all'ultimo e la paletta (con
-- il cerchio che avvisa) si abbatte sul nemico: "SCIAF!" "SCIAF!" e l'ultima "SCIAAAF!" lo stende.
-- Il tafano fa una giravolta e se la ride: "BZZ BZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAD = Color3.fromRGB(240, 70, 90)
	local HANDLE = Color3.fromRGB(250, 220, 90)

	local function swatter(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PAD)
		local cF = item.colors[2] or Color3.fromRGB(80, 200, 190)
		local hv = me.hover or 0
		S.hold(me, 3.1)
		S.say(model, "ZZZ... NON MI PRENDI!", cF, 0.8)
		local L = 4.5
		local st = { ang = 1.4, H = nil, d = Vector3.new(0, 0, -1), dodge = 0 }
		local handle = S.part({ size = Vector3.new(0.3, 0.3, L), color = HANDLE, life = 3 })
		local pad = S.part({ size = Vector3.new(3.4, 0.2, 3.4), color = item.colors[1] or PAD, life = 3 })
		local rim = S.part({ size = Vector3.new(3.8, 0.15, 3.8), color = HANDLE, transp = 0.3, life = 3 })
		local function aimAt(spot)
			st.d = G.flatDir(G.pos(rec.ps.unit or me), spot)
			st.H = spot - st.d * (L + 1.7) + UP * 0.4
		end
		aimAt(S.ground(G.pos(t)))
		S.loop(function(dt, tt)
			if not (pad.Parent and me.alive) then
				return false
			end
			local base = CFrame.lookAt(st.H, st.H + st.d) * CFrame.Angles(st.ang, 0, 0)
			handle.CFrame = base * CFrame.new(0, 0, -L / 2)
			pad.CFrame = base * CFrame.new(0, 0, -(L + 1.7))
			rim.CFrame = pad.CFrame
			-- il tafano ronza attorno alla testa del nemico
			if t.alive then
				local an = tt * 9
				local side = Vector3.new(-st.d.Z, 0, st.d.X)
				me.pos = S.ground(G.pos(t) + Vector3.new(math.cos(an) * 2.2, 0, math.sin(an) * 2.2) + side * st.dodge)
				me.hover = hv + (t.height or 5) * 0.8
			end
			return true
		end, 3)
		local function swat(at, n)
			local spot
			G.after(at - 0.65, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				spot = S.ground(G.pos(t))
				aimAt(spot)
				S.warn(spot, 2.6, 0.65, c)
				local a0 = st.ang
				S.anim(0.3, function(a)
					st.ang = a0 + (1.4 - a0) * a
				end)
			end, "tafano alza")
			G.after(at - 0.12, function()
				if not (spot and me.alive and S.alive(rec)) then
					return
				end
				st.dodge = (n % 2 == 0) and 4 or -4
				S.anim(0.12, function(a)
					st.ang = 1.4 * (1 - a) + 0.02
				end, function()
					local big = n == 3
					S.show("label", spot + UP * 4, { tx = big and "SCIAAAF!" or "SCIAF!", c = c, size = big and 1.3 or 0.9 })
					S.fx("thud", { pos = spot, r = 2.2 })
					S.hit(me, spot, 2.6, (big and 6 or 3) * k, { knock = big and 30 or 6, stun = big and 0.6 or 0, fx = item.fx, bag = rec })
					st.dodge = 0
					if not big then
						S.say(model, "MANCATO!", cF, 0.4)
					end
				end)
			end, "tafano sciaf")
		end
		swat(0.85, 1)
		swat(1.6, 2)
		swat(2.35, 3)
		G.after(2.6, function()
			if me.alive and model.Parent then
				S.say(model, "BZZ BZZ!", cF, 0.6)
			end
			S.fade(pad, 0.4)
			S.fade(rim, 0.4)
			S.fade(handle, 0.4)
		end, "tafano ride")
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 8,
				range = 24,
				pause = 3,
				fn = function(me, t)
					return swatter(me, t, rec)
				end,
			}
		end,
	}
end

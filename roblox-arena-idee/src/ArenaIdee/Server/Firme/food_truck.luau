-- FOOD TRUCK (stella M, mount): guidi la cucina su ruote e friggi i nemici come sempre. Ogni tanto pero'
-- il furgone frena di lato e srotola la sua TENDA A RIGHE verso il nemico, "CRIC CRIC CRIC!": l'ombra a
-- terra e' l'avviso. La tenda si alza dritta come un acchiappamosche e giu': "FLAP!", sfrigolante. Poi si
-- riavvolge di colpo, "SRRRT!", e il rullo lo lancia per aria. "CHIUSO PER FERIE!" e si riparte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 50, 45)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local NS = 4
	local W = 1.4

	local function awning(me, t, rec)
		local model = me.model
		if rec.tendaBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local u = S.owner(rec)
		if not (u and u.alive) then
			return false
		end
		rec.tendaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or RED
		local cY = item.colors[1] or Color3.fromRGB(255, 210, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 40))
		S.hold(me, 2.7)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, T)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local h = math.clamp(me.height or 6, 4, 9)
		local H0 = S.ground(me.pos) + d * 2.5 + UP * (h * 0.6)
		local Lw = math.clamp((T - S.ground(me.pos)).Magnitude - 2.5 + 2, 4, 18)
		local down = -math.atan2(h * 0.6, Lw)
		local L = 2.8
		local stripes = {}
		for i = 1, NS do
			stripes[i] = S.part({ size = Vector3.new(W, 0.15, 1), color = (i % 2 == 0) and WHITE or cR, mat = "Fabric", life = L })
		end
		local roller = S.part({ shape = "Cylinder", size = Vector3.new(NS * W + 0.4, 0.7, 0.7), color = cY, mat = "Metal", life = L })
		local st = { len = 0.2, ang = 0 }
		S.loop(function(dt, tt)
			if not (roller.Parent and S.alive(rec)) then
				return false
			end
			local base = CFrame.lookAt(H0, H0 + d) * CFrame.Angles(st.ang, 0, 0)
			for i = 1, NS do
				stripes[i].Size = Vector3.new(W, 0.15, st.len)
				stripes[i].CFrame = base * CFrame.new((i - (NS + 1) / 2) * W, math.sin(tt * 12 + i) * 0.04, -st.len / 2)
			end
			roller.CFrame = base * CFrame.new(0, 0, -st.len)
			return true
		end, L)
		S.say(model, "CRIC CRIC CRIC!", cY, 0.6)
		S.warn(T, 4, 1.1, c)
		S.anim(0.5, function(a)
			st.len = 0.2 + (Lw - 0.2) * S.ease.out(a)
		end)
		S.seq({
			{ 0.55, function()
				S.anim(0.45, function(a)
					st.ang = 1.2 * S.ease.out(a)
				end)
			end },
			{ 1.0, function()
				S.anim(0.1, function(a)
					st.ang = 1.2 + (down - 1.2) * a
				end)
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 5, { tx = "FLAP!", c = cR, size = 1.2 })
				S.show("smoke", T + UP, { c = Color3.fromRGB(200, 200, 200), n = 4 })
				S.shake(T, 0.5)
				S.hit(me, T, 4, 7 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
				S.warn(T, 4.5, 0.65, c)
			end },
			{ 1.6, function()
				S.say(roller, "SFRIGOLA...", c, 0.5)
			end },
			{ 1.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 6, { tx = "SRRRT!", c = cY, size = 1.3 })
				S.hit(me, T, 4.5, 6 * k, { knock = 10, up = 22, fx = item.fx, bag = rec })
				local l0 = st.len
				S.anim(0.25, function(a)
					st.len = l0 * (1 - a) + 0.2 * a
					st.ang = down * (1 - a)
				end)
			end },
			{ 2.2, function()
				if model.Parent then
					S.say(model, "CHIUSO PER FERIE!", cY, 0.7)
				end
				for i = 1, NS do
					S.fade(stripes[i], 0.3)
				end
				S.fade(roller, 0.3)
			end },
			{ 2.7, function()
				rec.tendaBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 18, pause = 2.5, next = G.now() + 0.5, fn = function(me, t)
				return awning(me, t, rec)
			end }
		end,
	}
end

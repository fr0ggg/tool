-- FENICOTTERO GONFIABILE (stella P, mount): il fenicottero di plastica che si alza in volo e carica resta.
-- Ogni tanto pero' tira indietro il suo lungo collo di gomma e lo arrotola come una MOLLA, "NNNGH..."
-- (il cerchio rosa sul nemico e' l'avviso). Poi "SDENG!": il collo scatta lunghissimo, il becco fa "TOC!"
-- in testa al nemico e lo pizzica, poi il collo si raddrizza di colpo e lo lancia in aria: "VOLA ANCHE TU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 9

	local function neck(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or Color3.fromRGB(255, 130, 180)
		local cF = item.colors[2] or Color3.fromRGB(240, 60, 150)
		local c = G.fxColor(item.fx, cF)
		S.hold(me, 3.2)
		local L = 3.2
		local h = S.height(model)
		local P = S.ground(G.pos(t))
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and cF or cP, life = L })
		end
		local beak = S.part({ size = Vector3.new(0.7, 0.7, 1.6), color = Color3.fromRGB(40, 40, 40), life = L })
		local eye = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cP, life = L })
		-- reach = 0 arrotolato, 1 teso fino al bersaglio; coil = quanto e' a molla; lift = becco in alto
		local st = { reach = 0.15, coil = 0, lift = 0, tip = nil }
		S.loop(function(dt, tt)
			if not (model.Parent and me.alive and segs[1].Parent) then
				for i = 1, N do
					S.remove(segs[i])
				end
				S.remove(beak)
				S.remove(eye)
				return false
			end
			local base = S.cf(model).Position + UP * h * 0.45
			local goal = P + UP * (3 + st.lift)
			local d = G.flatDir(base, goal)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			me.facing = d
			local side = Vector3.new(-d.Z, 0, d.X)
			local tip = base:Lerp(goal, st.reach) + UP * (1 - st.reach) * 2
			for i = 1, N do
				local f = i / N
				local zig = ((i % 2 == 0) and 1 or -1) * st.coil * 1.2
				segs[i].CFrame = CFrame.new(base:Lerp(tip, f) + side * zig + UP * math.sin(f * math.pi) * (1 - st.reach) * 1.5)
			end
			eye.CFrame = CFrame.new(tip + UP * 0.6)
			beak.CFrame = S.face(tip, d) * CFrame.new(0, 0.2, -1.4) * CFrame.Angles(-0.5, 0, 0)
			st.tip = tip
			return tt < L - 0.05
		end, L)
		S.say(model, "NNNGH...", cP, 0.8)
		S.warn(P, 4, 0.9, c)
		S.anim(0.8, function(a)
			st.coil = a
			st.reach = 0.15 - 0.1 * a
		end)
		G.after(0.9, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.anim(0.15, function(a)
				st.coil = 1 - a
				st.reach = 0.05 + 0.95 * S.ease.back(a)
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC!", c = cF, size = 1.3 })
				S.hit(me, P, 3.5, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
				S.warn(P, 3.5, 0.65, c)
			end)
			S.say(model, "SDENG!", cF, 0.6)
		end, "fenicottero scatto")
		G.after(1.75, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.anim(0.3, function(a)
				st.lift = 9 * S.ease.out(a)
				st.reach = 1 - 0.4 * a
			end)
			S.show("label", P + UP * 9, { tx = "VOLA ANCHE TU!", c = cP, size = 1.2 })
			S.show("sparkle", P + UP * 3, { c = cP, n = 10 })
			S.hit(me, P, 4, 8 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
		end, "fenicottero lancio")
		G.after(2.3, function()
			S.anim(0.5, function(a)
				st.reach = 0.6 - 0.45 * a
				st.lift = 9 * (1 - a)
			end)
		end, "fenicottero ritorno")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 20,
				pause = 3.2,
				next = G.now() + 0.3,
				fn = function(me, t)
					return neck(me, t, rec)
				end,
			}
		end,
	}
end

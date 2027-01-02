-- FISARMONICA (stella H, force): il risucchio normale resta. Al primo colpo e poi ogni quattro il mantice
-- si allunga come un serpente a fisarmonica lungo la corsia illuminata: "FIIIUUU...". La testa del mantice
-- acchiappa il nemico ("STRIZZ!"), poi il mantice si richiude e lo trascina davanti a te. Ultima nota:
-- "PAAAH!", un accordo fortissimo che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8

	local function bellows(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local c2 = item.colors[2] or Color3.fromRGB(245, 245, 240)
		local c = G.fxColor(item.fx, c1)
		local d = G.flatDir(G.pos(u), G.pos(e))
		local L = math.clamp((G.pos(e) - G.pos(u)).Magnitude - 1, 6, 24)
		local function origin()
			if u.alive and u.root then
				return u.root.Position + d * 2
			end
			return nil
		end
		local o0 = origin()
		S.part({ size = Vector3.new(2.4 * sz, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.7,
			cf = S.face(S.ground(o0) + d * (L / 2) + UP * 0.08, d) })
		S.say(u.model, "FIIIUUU...", c, 0.6)
		local pleats = {}
		for i = 1, N do
			pleats[i] = S.part({ size = Vector3.new(2.6 * sz, 2.6 * sz, 0.25), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = 2 })
		end
		local head = S.part({ size = Vector3.new(3 * sz, 3 * sz, 0.6), color = c1, life = 2 })
		local st = { len = 1, seen = {} }
		S.loop(function(dt, t)
			local o = origin()
			if not (o and head.Parent) then
				return false
			end
			for i = 1, N do
				local p = o + d * (st.len * (i - 0.5) / N)
				pleats[i].CFrame = S.face(p, d) * CFrame.Angles(0, (i % 2 == 0) and 0.45 or -0.45, 0)
			end
			local tip = o + d * st.len
			head.CFrame = S.face(tip, d)
			if st.v and st.v.alive then
				local off = tip + d * 2 - G.pos(st.v)
				local fl = Vector3.new(off.X, 0, off.Z)
				if fl.Magnitude > 0.5 then
					G.pull(st.v, fl.Unit * math.min(fl.Magnitude, 40 * dt))
				end
			end
			return t < 1.9
		end, 2)
		-- si allunga lungo la corsia
		G.after(0.1, function()
			S.anim(0.5, function(a)
				st.len = 1 + (L - 1) * S.ease.out(a)
			end, function()
				local o = origin()
				if not (o and head.Parent) then
					return
				end
				local hits = S.sweep(u, o + d * (L * 0.5), o + d * (L + 1), 2.2 * sz, 5 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = w }, st.seen)
				st.v = hits[1]
				S.warn(S.ground(o + d * 6), 6 * sz, 0.55, c2)
				S.show("label", head.Position + UP * 3, { tx = st.v and "STRIZZ!" or "FIUU...", c = c2, size = 1 })
				-- si richiude e lo trascina
				S.anim(0.5, function(a)
					st.len = L + (4 - L) * S.ease.inOut(a)
				end)
			end)
		end, "mantice")
		-- accordo finale
		G.after(1.2, function()
			local o = origin()
			if not (o and head.Parent) then
				return
			end
			st.v = nil
			S.show("label", o + d * 5 + UP * 4, { tx = "PAAAH!", c = c, size = 1.3 })
			S.fx("cone", { c = c, dir = d, from = o, range = 12 })
			S.cone(u, o, d, 12, 70, 6 * k, { knock = 55, up = 15, fx = item.fx, bag = w })
			for i = 1, N do
				S.fade(pleats[i], 0.4)
			end
			S.fade(head, 0.4)
		end, "mantice accordo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			bellows(ps, item, w)
		end,
	}
end

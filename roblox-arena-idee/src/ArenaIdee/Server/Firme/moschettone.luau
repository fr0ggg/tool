-- MOSCHETTONE (stella I, melee): i colpi rapidi da scalatore restano. Al primo colpo e poi ogni quarto un
-- chiodo da roccia si pianta per terra accanto al nemico, "TIN! TIN!", e il moschettone ci si aggancia con
-- una corda legata a lui: "CLAC!". Se prova a scappare oltre il cerchio la corda lo strattona indietro.
-- Poi la corda va in tiro e lo fa girare come un pendolo attorno al chiodo... e lo molla: "VOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local ROPE = Color3.fromRGB(240, 120, 40)

	local function rope(p, a, b)
		local L = (b - a).Magnitude
		if L < 0.05 then
			return
		end
		p.Size = Vector3.new(0.25, 0.25, L)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function belay(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local metal = item.colors[1] or STEEL
		local cord = item.colors[2] or ROPE
		local c = G.fxColor(item.fx, cord)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P + side * 3
		local LEASH = 7
		-- il chiodo che scende piantandosi
		local piton = S.part({ size = Vector3.new(0.4, 2.4, 0.4), color = metal, mat = "Metal", life = 3 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.4, 1.4), color = cord, mat = "Metal", life = 3 })
		local line = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cord, mat = "Fabric", transp = 1, life = 3 })
		S.anim(0.35, function(a)
			if piton.Parent then
				piton.CFrame = CFrame.new(A + UP * (6 - 5 * a))
			end
		end)
		S.warn(A, LEASH, 0.9, c)
		S.seq({
			{ 0.2, function()
				S.show("label", A + UP * 4, { tx = "TIN! TIN!", c = metal, size = 0.8 })
				S.fx("thud", { pos = A, r = 1.5 })
			end },
			{ 0.4, function()
				if line.Parent then
					line.Transparency = 0
					S.show("label", A + UP * 5, { tx = "CLAC!", c = cord, size = 1 })
				end
			end },
		})
		local st = { tug = 0, swing = false, ang = 0 }
		S.loop(function(dt, t)
			if st.done or not (line.Parent and e.alive and u.alive) then
				return false
			end
			local tp = G.pos(e)
			local top = A + UP * 2.2
			ring.CFrame = CFrame.new(top) * CFrame.Angles(0, t * 2, 0)
			rope(line, top, tp + UP * 0.5)
			local off = Vector3.new(tp.X - A.X, 0, tp.Z - A.Z)
			if st.swing then
				-- pendolo attorno al chiodo
				st.ang = st.ang + dt * 7
				local want = A + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 5
				G.pull(e, Vector3.new(want.X - tp.X, 0, want.Z - tp.Z) * 0.5)
			elseif t > 0.4 and off.Magnitude > LEASH then
				G.pull(e, -off.Unit * (off.Magnitude - LEASH + 1))
				if t > st.tug then
					st.tug = t + 0.5
					S.show("label", tp + UP * 4, { tx = "STRAPPO!", c = cord, size = 0.7 })
					S.hitOne(u, e, 2 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end
			return t < 2.4
		end, 2.6)
		S.seq({
			{ 0.9, function()
				if not (e.alive and line.Parent) then
					return
				end
				local tp = G.pos(e)
				local o = Vector3.new(tp.X - A.X, 0, tp.Z - A.Z)
				st.ang = o.Magnitude > 0.1 and math.atan2(o.Z, o.X) or 0
				st.swing = true
				S.say(A + UP * 4, "IN TIRO!", cord, 0.7)
				S.warn(A, 6.5, 0.9, c)
				S.hitOne(u, e, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
			end },
			{ 1.8, function()
				if not line.Parent then
					return
				end
				st.swing = false
				st.done = true
				local tp = e.alive and G.pos(e) or P
				S.show("label", tp + UP * 5, { tx = "VOLO!", c = c, size = 1.3 })
				S.fx("swing", { c = cord, model = u.model, n = 1, reach = 6, arc = 180 })
				S.hit(u, A, 7, 7 * k, { knock = 40, up = 10, stun = 0.5, fx = item.fx, bag = w })
				S.fade(line, 0.3)
				S.fade(ring, 0.5)
				S.fade(piton, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.belayBusy or 0) then
				return
			end
			w.belayBusy = G.now() + 2.6
			belay(ps, item, w)
		end,
	}
end

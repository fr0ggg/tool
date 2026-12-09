-- AEREO RADIOCOMANDATO (stella M, summon): l'aeroplanino fa i giri sopra i nemici e mitraglia come sempre.
-- Ogni tanto accanto a te compare il TELECOMANDO con l'antenna che fa "BIP BIP!", e un secondo aeroplanino
-- parte a volo radente trascinando uno STRISCIONE pubblicitario con scritto "OCCHIO ALLA TESTA!": la
-- striscia per terra mostra la rotta e chi ci sta sopra viene spazzato via. In fondo lo striscione si
-- sgancia, torna indietro svolazzando e cade addosso al nemico avvolgendolo: "INCARTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(250, 248, 235)
	local ROPE = Color3.fromRGB(120, 100, 80)
	local BOX = Color3.fromRGB(40, 40, 50)

	local function banner(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and u.root and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(250, 210, 40)
		local c2 = item.colors[2] or Color3.fromRGB(230, 50, 50)
		local c = G.fxColor(item.fx, c2)
		local L = 3.4
		local P = S.ground(G.pos(target))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = P - d * 16 + UP * 5
		local E = P + d * 16 + UP * 5
		S.hold(me, 1)
		-- il telecomando vicino a te
		local R0 = G.pos(u) + Vector3.new(-d.Z, 0, d.X) * 2.5 + UP * 1.5
		local remote = S.part({ size = Vector3.new(1.6, 1, 0.5), color = BOX, life = L, cf = S.face(R0, d) })
		local ant = S.part({ size = Vector3.new(0.15, 2, 0.15), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		S.loop(function(dt, t)
			if not ant.Parent then
				return false
			end
			ant.CFrame = remote.CFrame * CFrame.new(0.5, 1.4, 0) * CFrame.Angles(0, 0, math.sin(t * 18) * 0.3)
			return true
		end, L)
		S.say(remote, "BIP BIP!", c1, 0.6)
		-- rotta segnata per terra
		local strip = S.part({ size = Vector3.new(3, 0.1, 32), color = c, neon = true, transp = 0.6, life = 2, cf = CFrame.lookAt(P + UP * 0.1, P + d + UP * 0.1) })
		S.warn(P, 3, 0.8, c)
		local ok, plane = pcall(S.model, item, { height = 2 })
		if not ok or not plane then
			plane = S.part({ size = Vector3.new(3, 0.6, 2), color = c1 })
		end
		S.remove(plane, L)
		local flag = S.part({ size = Vector3.new(0.2, 2, 7), color = CLOTH, mat = "Fabric", life = L })
		local rope = S.part({ size = Vector3.new(0.12, 0.12, 3), color = ROPE, life = L })
		local st = { p = me.pos + UP * 3, tow = true, seen = {} }
		local prevB = nil
		S.loop(function()
			if not plane.Parent then
				return false
			end
			S.place(plane, CFrame.lookAt(st.p, st.p + d))
			if st.tow then
				local fp = st.p - d * 3
				local bc = Vector3.new(fp.X, P.Y + 2.5, fp.Z) - d * 3.5
				flag.CFrame = CFrame.lookAt(bc, bc + d) * CFrame.Angles(0, 0, math.sin(G.now() * 20) * 0.08)
				local rs, re = st.p, bc + d * 3.5
				rope.Size = Vector3.new(0.12, 0.12, math.max(0.2, (re - rs).Magnitude))
				rope.CFrame = CFrame.lookAt((rs + re) / 2, re)
				if prevB and st.hit and S.alive(rec) and u.alive then
					S.sweep(u, prevB, bc, 1.8, 8 * k, { knock = 22, up = 4, fx = item.fx, bag = rec }, st.seen)
				end
				prevB = bc
			end
			return true
		end, L)
		local p0 = st.p
		S.anim(0.6, function(a)
			st.p = p0:Lerp(A, S.ease.inOut(a))
		end, function()
			S.say(flag, "OCCHIO ALLA TESTA!", c2, 1)
			st.hit = true
			S.anim(1, function(a)
				st.p = A:Lerp(E, a)
			end, function()
				-- lo striscione si sgancia e torna indietro sul nemico
				st.tow = false
				rope.Transparency = 1
				S.warn(P, 4, 0.75, c)
				local from = flag.Position
				S.anim(0.75, function(a)
					if flag.Parent then
						local p = from:Lerp(P + UP * 1.5, a) + UP * math.sin(a * math.pi) * 5
						flag.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(a * 3, 0, a * 1.5)
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "INCARTATO!", c = c1, size = 1.3 })
					S.hit(u, P, 4, 5 * k, { knock = 4, slow = 1.5, stun = 0.5, fx = item.fx, bag = rec })
					S.fade(flag, 0.5)
				end)
				local q = st.p
				S.anim(0.8, function(a)
					st.p = q + d * 10 * a + UP * 14 * a * a
				end, function()
					S.fade(plane, 0.2)
					S.fade(remote, 0.2)
				end)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 1,
				next = G.now() + 0.5,
				fn = function(me, t)
					return banner(me, t, rec)
				end,
			}
		end,
	}
end

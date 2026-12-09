-- QUETZALCOATLO (stella I, evocazione): il pterosauro alto come una giraffa combatte come sempre. Ogni
-- tanto pero' punta le ali a terra come due stampelle e si lancia in cielo con un balzo ("SALTO SULLE
-- ALI!"). Lassu' plana e la sua OMBRA GIGANTE con le ali aperte scivola per terra fino al nemico: quando
-- l'ombra si ferma su di lui ("CHI HA SPENTO IL SOLE?") arriva la picchiata. Poi, come una cicogna
-- enorme, gli da' una beccata: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(25, 20, 35)
	local BEAK = Color3.fromRGB(230, 170, 60)

	local function soar(me, t, rec)
		if me.ombra or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(220, 60, 50))
		me.ombra = true
		S.hold(me, 3.5)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local from, h0 = me.pos, me.hover or 0
		local W = 1.4 * math.clamp(item.size or 1, 0.8, 1.6)
		-- l'ombra: corpo, due ali e la testa a punta (sagoma piatta per terra)
		local sh = {
			{ p = S.part({ size = Vector3.new(2 * W, 0.08, 7 * W), color = SHADOW, transp = 0.45, life = 3.6 }), off = CFrame.new() },
			{ p = S.part({ size = Vector3.new(8 * W, 0.08, 2.4 * W), color = SHADOW, transp = 0.45, life = 3.6 }), off = CFrame.new(-4.5 * W, 0, 0.8 * W) * CFrame.Angles(0, math.rad(-12), 0) },
			{ p = S.part({ size = Vector3.new(8 * W, 0.08, 2.4 * W), color = SHADOW, transp = 0.45, life = 3.6 }), off = CFrame.new(4.5 * W, 0, 0.8 * W) * CFrame.Angles(0, math.rad(12), 0) },
			{ p = S.part({ size = Vector3.new(0.8 * W, 0.08, 4 * W), color = SHADOW, transp = 0.45, life = 3.6 }), off = CFrame.new(0, 0, -5 * W) },
		}
		local st = { dark = 0.45 }
		S.loop(function()
			if not (sh[1].p.Parent and me.alive) then
				return false
			end
			local base = S.face(S.ground(me.pos) + UP * 0.1, d)
			for i = 1, #sh do
				if sh[i].p.Parent then
					sh[i].p.CFrame = base * sh[i].off
					sh[i].p.Transparency = st.dark
				end
			end
			return true
		end, 3.6)
		-- il balzo sulle ali
		S.say(me.model, "SALTO SULLE ALI!", c, 0.8)
		S.pose(me.model, "WingL", CFrame.Angles(0, 0, math.rad(-60)), 0.2)
		S.pose(me.model, "WingR", CFrame.Angles(0, 0, math.rad(60)), 0.2)
		S.fx("jump", { pos = S.ground(from), c = c })
		S.anim(0.5, function(a)
			if me.alive then
				me.hover = h0 + 20 * S.ease.out(a)
			end
		end)
		-- plana verso il nemico: l'ombra gli scivola addosso
		S.anim(0.8, function(a)
			if me.alive then
				me.pos = from:Lerp(P - d * 1.5, S.ease.inOut(a))
				me.facing = d
			end
		end)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.dark = 0.15
				S.warn(P, 5, 0.75, c)
				S.show("bubble", P + UP * 4, { tx = "CHI HA SPENTO IL SOLE?", c = Color3.new(1, 1, 1) })
				S.pose(me.model, "WingL", CFrame.Angles(0, 0, math.rad(30)), 0.3)
				S.pose(me.model, "WingR", CFrame.Angles(0, 0, math.rad(-30)), 0.3)
			end },
			-- la picchiata
			{ 1.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local hy = me.hover or 20
				S.anim(0.2, function(a)
					if me.alive then
						me.hover = hy * (1 - a * a)
						me.pos = P - d * 1.5
					end
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PICCHIATA!", c = c, size = 1.2 })
					S.fx("quake", { pos = P, r = 5 })
					S.shake(P, 0.7)
					S.hit(me, P, 5, 9 * k, { knock = 20, up = 12, fx = item.fx, bag = rec })
					st.dark = 0.7
				end)
			end },
			-- la beccata da cicogna gigante
			{ 2.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local Q = S.ground(t.alive and G.pos(t) or P)
				S.warn(Q, 3, 0.6, BEAK)
				S.say(me.model, "SPUNTINO!", c, 0.6)
				local A = S.ground(me.pos) + UP * 5
				local beak = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1, 4 * W), color = BEAK, life = 1.4 })
				beak.CFrame = CFrame.lookAt(A, Q + UP * 1.5)
				G.after(0.6, function()
					if not (S.alive(rec) and me.alive and beak.Parent) then
						S.remove(beak)
						return
					end
					local B = Q + UP * 1.2
					S.anim(0.1, function(a)
						if beak.Parent then
							beak.CFrame = CFrame.lookAt(A:Lerp(B, a), B + (B - A).Unit)
						end
					end, function()
						S.show("label", Q + UP * 4, { tx = "TOC!", c = BEAK, size = 0.9 })
						S.hit(me, Q, 3, 4 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
						S.fade(beak, 0.4)
					end)
				end, "quetzalcoatlo becco")
			end },
			{ 3.0, function()
				for i = 1, #sh do
					S.fade(sh[i].p, 0.5)
				end
				S.pose(me.model, "WingL", CFrame.new(), 0.3)
				S.pose(me.model, "WingR", CFrame.new(), 0.3)
			end },
			{ 3.5, function()
				me.ombra = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 45,
				next = G.now() + 0.4,
				fn = function(me, t)
					return soar(me, t, rec)
				end,
			}
		end,
	}
end

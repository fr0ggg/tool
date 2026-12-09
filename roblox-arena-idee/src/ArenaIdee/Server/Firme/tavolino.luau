-- TAVOLINO (stella L, trap): gli spigoli a terra che stordiscono restano. In piu' accanto al nemico spunta
-- un TAVOLINO da salotto col piano di vetro che si avvicina in punta di gambe: "TIP... TAP...". Si gira con
-- lo spigolo verso i suoi piedi, "OCCHIO AL MIGNOLO!" (il cerchio e' l'avviso), prende la rincorsa e...
-- "AHIA!!": lui saltella su un piede con le stelline. Il tavolino ridacchia, "UN ALTRO?", e fa il bis: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(85, 50, 30)
	local GLASS = Color3.fromRGB(180, 220, 235)
	local CORNER = math.atan2(2, 1.3)
	local LEGS = { { 1.7, 1 }, { -1.7, 1 }, { 1.7, -1 }, { -1.7, -1 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cV = item.colors[2] or GLASS
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 70))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local top = S.part({ size = Vector3.new(4, 0.4, 2.6), color = cW, mat = "Wood", life = L })
				local glass = S.part({ size = Vector3.new(3.4, 0.12, 2), color = cV, mat = "Glass", transp = 0.35, life = L })
				local legs = {}
				for i = 1, 4 do
					legs[i] = S.part({ size = Vector3.new(0.35, 1.8, 0.35), color = cW, mat = "Wood", life = L })
				end
				-- pos = centro a terra; yaw = rotazione; walk = gambe che camminano; lean = rincorsa
				local st = { pos = S.ground(P + side * 10), yaw = 0, walk = 0, lean = 0, grow = 0, bob = 0 }
				local look = -side
				S.loop(function(dt, t)
					if not top.Parent then
						return false
					end
					local g = st.grow
					local f = CFrame.lookAt(st.pos, st.pos + look) * CFrame.Angles(0, st.yaw, 0)
					local hop = math.abs(math.sin(t * 12)) * 0.35 * st.walk + math.abs(math.sin(t * 20)) * 0.3 * st.bob
					local tf = f * CFrame.new(0, (2 + hop) * g, 0) * CFrame.Angles(st.lean, 0, 0)
					top.CFrame = tf
					glass.CFrame = tf * CFrame.new(0, 0.22, 0)
					for i = 1, 4 do
						local lg = LEGS[i]
						local lift = math.max(0, math.sin(t * 12 + i * 1.6)) * 0.5 * st.walk
						legs[i].CFrame = tf * CFrame.new(lg[1], -1 + lift, lg[2])
					end
					return true
				end, L)
				S.anim(0.25, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(top, "TIP... TAP...", c, 0.8)
				st.walk = 1
				local p0 = st.pos
				local p1 = S.ground(P + side * 6)
				S.anim(0.7, function(a)
					st.pos = p0:Lerp(p1, a)
				end)
				local function strike(at, dmg, txt, opts)
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 3.5, at, c)
					local target = P
					-- lo spigolo (angolo del piano) va a finire proprio sui piedi del nemico
					local back = S.ground(target + side * 4.6)
					local hit = S.ground(target + side * 2.2)
					S.anim(0.35, function(a)
						st.yaw = CORNER * S.ease.out(a)
						st.pos = st.pos:Lerp(back, a)
						st.lean = -0.25 * a
					end)
					G.after(at - 0.12, function()
						S.anim(0.12, function(a)
							st.pos = back:Lerp(hit, a)
							st.lean = -0.25 + 0.35 * a
						end)
					end, "tavolino carica")
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", target + UP * 6, { tx = txt, c = c, size = 1.3 })
						S.show("glyphs", target + UP * 5, { tx = "*", c = c, n = 5 })
						S.fx("thud", { pos = target, r = 3 })
						opts.fx = item.fx
						opts.bag = rec
						S.hit(u, target, 3.5, dmg * k, opts)
					end, "tavolino spigolo")
				end
				S.seq({
					{ 0.6, function()
						st.walk = 0.4
						S.say(top, "OCCHIO AL MIGNOLO!", c, 0.9)
						strike(0.9, 6, "AHIA!!", { knock = 4, up = 14, stun = 0.8 })
					end },
					{ 1.6, function()
						st.walk = 0
						st.bob = 1
						S.say(top, "EH EH EH!", cV, 0.6)
					end },
					{ 2.1, function()
						st.bob = 0
						S.say(top, "UN ALTRO?", c, 0.6)
						strike(0.65, 3.5, "TOC!", { knock = 10, stun = 0.4 })
					end },
					{ 3, function()
						S.fade(top, 0.35)
						S.fade(glass, 0.35)
						for i = 1, 4 do
							S.fade(legs[i], 0.35)
						end
					end },
				})
			end, "tavolino")
		end,
	}
end

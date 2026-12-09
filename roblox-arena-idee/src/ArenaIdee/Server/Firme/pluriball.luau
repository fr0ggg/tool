-- PLURIBALL (stella I, trap): le bolle-mina normali si posano come sempre. In piu' un rotolo di pluriball
-- gigante si srotola da te fino al nemico come un tappeto pieno di bolle (il tappeto e' l'avviso). Poi
-- le bolle scoppiano a catena verso di lui, "POP POP POP!", e sotto i suoi piedi se ne gonfia una enorme
-- che trema... "BLAM!": scoppio assordante che lo stordisce, e restano solo brandelli di plastica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLEAR = Color3.fromRGB(220, 240, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cS = item.colors[1] or CLEAR
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local O = G.pos(u)
				local P = S.ground(e and G.pos(e) or (O + dir * 15))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(O + d * 3)
				local B = P + d * 3
				local len = (B - A).Magnitude
				local W = 5 * sz
				local cols = math.clamp(math.floor(len / 2.4), 3, 9)
				local sheet = S.part({ size = Vector3.new(W, 0.1, 0.2), cf = S.face(A + UP * 0.06, d), color = cS, mat = "Glass", transp = 0.35, life = 3.1 })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(W, 1.6, 1.6), color = cS, mat = "Glass", transp = 0.2, life = 3.1 })
				local bubbles = {}
				S.warn(P, 3.5 * sz, 0.9, c)
				S.anim(0.4, function(a)
					local l = math.max(0.2, len * S.ease.out(a))
					if sheet.Parent then
						sheet.Size = Vector3.new(W, 0.1, l)
						sheet.CFrame = S.face(A + d * l / 2 + UP * 0.06, d)
					end
					if roll.Parent then
						roll.CFrame = S.face(A + d * l + UP * 0.8, d) * CFrame.Angles(-l, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end, function()
					S.fade(roll, 0.3)
					for i = 1, cols do
						for j = 1, 2 do
							local q = A + d * (i - 0.5) * len / cols + Vector3.new(-d.Z, 0, d.X) * (j - 1.5) * W * 0.5
							bubbles[#bubbles + 1] = { p = S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1.4) * sz, cf = CFrame.new(q + UP * 0.4), color = cS, mat = "Glass", transp = 0.3, life = 2.8 }), t = i / cols }
						end
					end
				end)
				local seen = {}
				S.seq({
					-- scoppi a catena verso il nemico
					{ 0.7, function()
						if not S.alive(rec) then
							return
						end
						S.say(A + UP * 3, "POP POP POP!", cS, 0.8)
						local prev = A
						S.anim(0.6, function(a)
							for i = 1, #bubbles do
								local b = bubbles[i]
								if b.p.Parent and a >= b.t then
									S.show("ring", b.p.Position, { c = cS, r = 1.5 })
									S.remove(b.p)
								end
							end
							local cur = A:Lerp(B, a)
							if u.alive then
								S.sweep(u, prev + UP, cur + UP, W * 0.5, 3 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
							end
							prev = cur
						end)
					end },
					-- la bolla gigante sotto il nemico
					{ 0.85, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 4.5 * sz, 1, c)
						local big = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(P), color = cS, mat = "Glass", transp = 0.4, life = 1.4 })
						S.anim(1, function(a)
							if big.Parent then
								local r = (1 + 7 * a) * sz * (1 + math.sin(a * 40) * 0.04)
								big.Size = Vector3.new(r, r * 0.7, r)
								big.CFrame = CFrame.new(P + UP * r * 0.2)
							end
						end, function()
							S.remove(big)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "BLAM!", c = c, size = 1.5 })
							S.show("shake", P, { r = 22, size = 0.8 })
							S.show("props", P + UP, { mode = "wedge", c = cS, n = 10, size = 0.5 })
							S.flash(P + UP * 2, CLEAR, 6)
							S.hit(u, P, 4.5 * sz, 9 * k, { knock = 26, up = 8, stun = 0.6, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.5, function()
						S.fade(sheet, 0.4)
						for i = 1, #bubbles do
							if bubbles[i].p.Parent then
								S.fade(bubbles[i].p, 0.3)
							end
						end
					end },
				})
			end, "pluriball")
		end,
	}
end

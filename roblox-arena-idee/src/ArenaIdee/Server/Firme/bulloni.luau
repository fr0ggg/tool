-- BULLONI (stella I, trappola): i bulloni sparsi che rallentano restano. In piu' attorno al nemico sei
-- bulloni giganti si alzano in piedi sulla testa e saltellano verso di lui come grilli, "TIC TIC TIC!"
-- (il cerchio e' l'avviso). Arrivati vicino gli saltano addosso tutti insieme e lo seppelliscono sotto
-- un MUCCHIO di ferraglia che lo rallenta. Il mucchio trema, "TRRR...", e scoppia: bulloni ovunque!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(150, 150, 158)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cA = item.colors[1] or IRON
			local cB = item.colors[2] or Color3.fromRGB(190, 195, 205)
			local fxc = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local b = {}
				for i = 1, N do
					local a = (i - 1) / N * math.pi * 2
					b[i] = {
						dir = Vector3.new(math.cos(a), 0, math.sin(a)),
						r = 10,
						h = 0,
						rot = CFrame.new(),
						shaft = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.7, 0.7) * sz, color = cA, mat = "DiamondPlate", life = 3.8 }),
						head = S.part({ size = Vector3.new(1.4, 0.6, 1.4) * sz, color = cB, mat = "Metal", life = 3.8 }),
					}
				end
				S.loop(function()
					if not b[1].shaft.Parent then
						return false
					end
					for i = 1, N do
						local q = b[i]
						local base = CFrame.new(P + q.dir * q.r + UP * (q.h + 1.5 * sz)) * q.rot
						q.head.CFrame = base * CFrame.new(0, -1.2 * sz, 0)
						q.shaft.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, 3.8)
				S.warn(P, 3.5, 1.5, fxc)
				S.show("bubble", P + UP * 8, { tx = "ARRIVANO I BULLONI!", c = cB })
				local function hop(n)
					G.after((n - 1) * 0.33, function()
						local r0 = 10 - (n - 1) * 2.2
						S.anim(0.28, function(a)
							for i = 1, N do
								b[i].r = r0 - 2.2 * a
								b[i].h = 2.2 * math.sin(a * math.pi)
							end
						end)
						S.show("label", P + UP * 5, { tx = "TIC!", c = cB, size = 0.7 })
					end, "bulloni salto")
				end
				for n = 1, 3 do
					hop(n)
				end
				S.seq({
					{ 1.1, function()
						S.anim(0.35, function(a)
							for i = 1, N do
								local q = b[i]
								q.r = 3.4 * (1 - a) + 0.5
								q.h = 4 * math.sin(a * math.pi) + a * (i % 3) * 0.9
								q.rot = CFrame.Angles(a * (i * 1.3), a * i, a * (2 - i * 0.4))
							end
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "MUCCHIO!", c = fxc, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.5, 8 * k, { knock = 0, slow = 2, stun = 0.5, fx = item.fx, bag = rec })
						S.warn(P, 5, 0.75, fxc)
						S.say(P + UP * 4, "TRRR...", cB, 0.7)
					end },
					{ 1.6, function()
						S.anim(0.6, function(a)
							for i = 1, N do
								b[i].r = 0.5 + math.sin(a * 60 + i) * 0.15
							end
						end)
					end },
					{ 2.25, function()
						S.anim(0.4, function(a)
							for i = 1, N do
								local q = b[i]
								q.r = 0.5 + 6 * a
								q.h = (i % 3) * 0.9 * (1 - a) + 4 * math.sin(a * math.pi)
								q.rot = CFrame.Angles(i * 1.3 + a * 6, i, math.pi / 2)
							end
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP * 2, { mode = "cyl", c = cA, c2 = cB, n = 12, size = 0.4 })
						S.show("label", P + UP * 6, { tx = "SPARPAGLIATI!", c = cB, size = 1.1 })
						S.hit(u, P, 5, 6 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						for i = 1, N do
							S.fade(b[i].shaft, 0.5)
							S.fade(b[i].head, 0.5)
						end
					end },
				})
			end, "bulloni")
		end,
	}
end

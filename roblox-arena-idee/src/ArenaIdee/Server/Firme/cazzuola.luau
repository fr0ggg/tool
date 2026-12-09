-- CAZZUOLA (stella I, costruzione): il muretto si tira su come sempre. In piu' una cazzuola gigante
-- scivola rasoterra sotto i piedi del nemico battendo tre colpetti, "TOC! TOC! TOC!" (cerchio d'avviso),
-- e poi lo gira come una frittata: "HOP!", e lui vola dritto in alto. Mentre ricade la cazzuola si mette
-- di piatto sopra di lui e lo aspetta: "SPLAT!", lo spiana per terra come malta fresca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local MORTAR = Color3.fromRGB(170, 165, 155)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or STEEL
			local cH = item.colors[2] or WOOD
			local fxc = G.fxColor(item.fx, MORTAR)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = 4.2 * sz
				local blade = S.part({ size = Vector3.new(B, 0.2, B), color = cB, mat = "Metal", life = 3 })
				local stem = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = cB, mat = "Metal", life = 3 })
				local grip = S.part({ shape = "Cylinder", size = Vector3.new(2.6 * sz, 0.7, 0.7), color = cH, mat = "Wood", life = 3 })
				local st = { pos = P + side * 9, y = 0.3, flip = 0 }
				S.loop(function()
					if not blade.Parent then
						return false
					end
					local hinge = B * 0.7
					local F = CFrame.lookAt(st.pos + UP * st.y, st.pos + UP * st.y + d) * CFrame.new(0, 0, hinge) * CFrame.Angles(st.flip, 0, 0) * CFrame.new(0, 0, -hinge)
					blade.CFrame = F * CFrame.Angles(0, math.pi / 4, 0)
					stem.CFrame = F * CFrame.new(0, 0.8, hinge) * CFrame.Angles(-0.4, 0, 0)
					grip.CFrame = F * CFrame.new(0, 1.6, hinge + 1.2 * sz) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, 3)
				S.warn(P, 3.5, 1, fxc)
				S.say(stem, "SOTTO SOTTO...", cB, 0.8)
				S.anim(0.7, function(a)
					st.pos = (P + side * 9):Lerp(P, S.ease.out(a))
				end)
				local function tap(i)
					G.after(0.15 + i * 0.22, function()
						S.anim(0.18, function(a)
							st.y = 0.3 + 1.2 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * (4 + i), { tx = "TOC!", c = cB, size = 0.7 })
					end, "cazzuola toc")
				end
				for i = 1, 3 do
					tap(i)
				end
				S.seq({
					{ 1, function()
						S.anim(0.22, function(a)
							st.flip = -1.6 * math.sin(a * math.pi)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "HOP!", c = fxc, size = 1.2 })
						S.hit(u, P, 3.5, 8 * k, { knock = 0, up = 28, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 1.25, function()
						S.warn(P, 3.5, 0.7, fxc)
						S.say(P + UP * 9, "E ORA... GIU'!", cB, 0.6)
						S.anim(0.35, function(a)
							st.y = 0.3 + 6 * S.ease.out(a)
						end)
					end },
					{ 1.95, function()
						S.anim(0.12, function(a)
							st.y = 6.3 - 6 * a
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAT!", c = fxc, size = 1.3 })
						S.show("props", P + UP * 0.5, { mode = "ball", c = fxc, n = 12, size = 0.4 })
						S.shake(P, 0.7)
						S.hit(u, P, 3.8, 6 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						for _, p in ipairs({ blade, stem, grip }) do
							S.fade(p, 0.5)
						end
					end },
				})
			end, "cazzuola")
		end,
	}
end

-- SPARAPUNTI (stella M, shoot): la raffica di punti metallici resta. In piu' sotto il nemico scivola un
-- foglio gigante, "AVVISO IMPORTANTE!", e accanto gli si mette uno sparapunti volante che lo fissa a terra
-- tutt'intorno: "CLACK! CLACK! CLACK!", sei punti sui bordi del foglio (mai addosso a lui). Lui resta
-- appiccicato all'avviso. Poi "E ORA... STRAPPO!": il foglio viene tirato via di colpo come una tovaglia,
-- i punti saltano via tintinnando e il nemico fa una capriola in aria: "ZRAAAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local BAND = Color3.fromRGB(230, 50, 50)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local SPOTS = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 }, { 0, -1 }, { 0, 1 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c = G.fxColor(item.fx, BAND)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local W, D = 4.6, 3.6
				local look = S.face(P + UP * 0.08, d)
				local sheet = S.part({ size = Vector3.new(W * 2, 0.1, D * 2), color = PAPER, life = L })
				local band = S.part({ size = Vector3.new(W * 2, 0.12, 1), color = BAND, life = L })
				local st = { off = Vector3.new(14, 0, 0), flip = 0 }
				S.loop(function()
					if not sheet.Parent then
						return false
					end
					local cf = look * CFrame.new(st.off) * CFrame.Angles(0, 0, st.flip)
					sheet.CFrame = cf
					band.CFrame = cf * CFrame.new(0, 0.02, -D + 0.6)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.off = Vector3.new(14 * (1 - S.ease.out(a)), 0, 0)
				end)
				-- lo sparapunti volante accanto al nemico
				local G0 = P + side * 7 + UP * 4
				local ok, gun = pcall(S.model, item, { height = 2.6 })
				if not ok or not gun then
					gun = S.part({ size = Vector3.new(1, 1.6, 2.6), color = c1 })
				end
				S.remove(gun, L)
				local gs = { kick = 0, aim = P }
				S.loop(function(dt, t)
					if not gun.Parent then
						return false
					end
					local gp = G0 + UP * math.sin(t * 4) * 0.3
					S.place(gun, CFrame.lookAt(gp, gs.aim) * CFrame.new(0, 0, gs.kick))
					gs.kick = math.max(0, gs.kick - dt * 6)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 8, "AVVISO IMPORTANTE!", BAND, 0.8)
				S.warn(P, 4.5, 1.0, c)
				local staples = {}
				local function shoot(i)
					local sp = SPOTS[i]
					local to = P + side * (sp[1] * (W - 0.6)) + d * (sp[2] * (D - 0.5)) + UP * 0.25
					gs.aim = to
					gs.kick = 0.8
					local bar = S.part({ size = Vector3.new(1.4, 0.18, 0.18), color = STEEL, mat = "Metal", life = L })
					local cf0 = CFrame.lookAt(G0, to)
					bar.CFrame = cf0
					staples[i] = bar
					S.fly(bar, G0, to, 0.12, 0, function()
						bar.CFrame = CFrame.lookAt(to, to + d) * CFrame.Angles(0, math.pi / 2, 0)
						S.show("label", to + UP * 3, { tx = "CLACK!", c = STEEL, size = 0.6 })
						S.fx("muzzle", { c = STEEL, pos = to })
					end)
				end
				S.seq({
					{ 0.45, function() shoot(1) end },
					{ 0.6, function() shoot(2) end },
					{ 0.75, function() shoot(3) end },
					{ 0.9, function() shoot(4) end },
					{ 1.05, function()
						shoot(5)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 6, "PINZATO ALL'AVVISO!", c1, 0.7)
						local _, list = S.hit(u, P, 4.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "sticky", 1.4)
						end
					end },
					{ 1.2, function() shoot(6) end },
					{ 1.55, function()
						S.say(gun, "E ORA... STRAPPO!", c1, 0.7)
						S.warn(P, 4.5, 0.7, c)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.off = Vector3.new(16 * a, 1.5 * a, 0)
							st.flip = a * 1.2
						end)
						S.show("label", P + UP * 7, { tx = "ZRAAAP!", c = BAND, size = 1.4 })
						for i = 1, #staples do
							local b = staples[i]
							if b and b.Parent then
								local away = b.Position + Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3)
								S.fly(b, b.Position, S.ground(away) + UP * 0.2, 0.5, 4, nil, 2)
							end
						end
						S.show("glyphs", P + UP * 3, { tx = "PLIN", c = STEEL, n = 4 })
						S.hit(u, P, 4.5, 8 * k, { knock = 16, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(sheet, 0.4)
						S.fade(band, 0.4)
						if gun.Parent then
							S.fade(gun, 0.4)
						end
						for i = 1, #staples do
							if staples[i] and staples[i].Parent then
								S.fade(staples[i], 0.4)
							end
						end
					end },
				})
			end, "sparapunti")
		end,
	}
end
